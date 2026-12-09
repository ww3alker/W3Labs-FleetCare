unit FleetCare.Infra.External.BrasilApiFipe;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Net.HttpClient,
  System.NetEncoding,
  System.JSON,
  FleetCare.Domain.Services;

type
  EFipeGatewayException = class(Exception);

  TTabelaReferenciaFipe = record
    Codigo: Integer;
    Mes: string;
  end;

  TModeloFipe = record
    Modelo: string;
    Codigo: string;
  end;

  TAnoFipe = record
    Nome: string;
    Codigo: string; // Ex: "1998-1"
  end;

  TBrasilApiFipeGateway = class(TInterfacedObject, IFipeGateway)
  private
    const
      BASE_URL = 'https://brasilapi.com.br/api/fipe';

    function GetJson(const AUrl: string): TJSONValue;
    function MontarUrl(const ACaminho: string; ATabelaReferencia: Integer = 0): string;
    function LimparCodigoFipe(const ACodigo: string): string;
    function ParseMoeda(const ATexto: string): Currency;
    function MapearDetalhes(const AJson: TJSONObject; const ACodigoFallback: string = ''): TDadosFipe;
    function TextoCorresponde(const ATextoBase, ABusca: string): Boolean;
  public
    // Métodos exigidos pela interface IFipeGateway
    function ConsultarPrecoPorCodigoFipe(const ACodigoFipe: string;
      AAnoModelo: Integer = 0): TDadosFipe; overload;
    function ListarMarcas(const ATipoVeiculo: string = 'carros'): TArray<TMarcaFipe>; overload;

    // Overloads com suporte a tabela de referência específica
    function ConsultarPrecoPorCodigoFipe(const ACodigoFipe: string;
      AAnoModelo, ATabelaReferencia: Integer): TDadosFipe; overload;
    function ListarMarcas(const ATipoVeiculo: string;
      ATabelaReferencia: Integer): TArray<TMarcaFipe>; overload;

    // Demais endpoints da BrasilAPI FIPE
    function ListarTabelasReferencia: TArray<TTabelaReferenciaFipe>;

    function ListarModelos(const ATipoVeiculo, ACodigoMarca: string;
      ATabelaReferencia: Integer = 0): TArray<TModeloFipe>;

    function ListarAnos(const ATipoVeiculo, ACodigoMarca, ACodigoModelo: string;
      ATabelaReferencia: Integer = 0): TArray<TAnoFipe>;

    function ConsultarDetalhes(const ATipoVeiculo, ACodigoMarca, ACodigoModelo,
      ACodigoAno: string; ATabelaReferencia: Integer = 0): TDadosFipe;

    // Descoberta automática percorrendo Marca -> Modelo -> Ano -> Detalhes
    function DescobrirFipePorVeiculo(const AMarca, AModelo: string; AAnoModelo: Integer;
      const ACombustivel: string = ''; const ATipoVeiculo: string = 'carros';
      ATabelaReferencia: Integer = 0): TDadosFipe;
  end;

implementation

{ TBrasilApiFipeGateway }

function TBrasilApiFipeGateway.MontarUrl(const ACaminho: string;
  ATabelaReferencia: Integer): string;
begin
  Result := BASE_URL + ACaminho;
  if ATabelaReferencia > 0 then
    Result := Format('%s?tabela_referencia=%d', [Result, ATabelaReferencia]);
end;

function TBrasilApiFipeGateway.LimparCodigoFipe(const ACodigo: string): string;
begin
  Result := StringReplace(Trim(ACodigo), ' ', '', [rfReplaceAll]);
  if Result.IsEmpty then
    raise EFipeGatewayException.Create('Informe o código FIPE para realizar a consulta.');
end;

function TBrasilApiFipeGateway.ParseMoeda(const ATexto: string): Currency;
var
  LLimpo: string;
  LFormato: TFormatSettings;
begin
  LLimpo := StringReplace(ATexto, 'R$', '', [rfReplaceAll, rfIgnoreCase]);
  LLimpo := StringReplace(LLimpo, '.', '', [rfReplaceAll]);
  LFormato := TFormatSettings.Create('pt-BR');

  if not TryStrToCurr(Trim(LLimpo), Result, LFormato) then
    Result := 0;
end;

function TBrasilApiFipeGateway.TextoCorresponde(const ATextoBase, ABusca: string): Boolean;
var
  LBase, LTermo: string;
begin
  LBase := AnsiLowerCase(Trim(ATextoBase));
  LTermo := AnsiLowerCase(Trim(ABusca));
  Result := (not LTermo.IsEmpty) and
            ((LBase = LTermo) or LBase.Contains(LTermo) or LTermo.Contains(LBase));
end;

function TBrasilApiFipeGateway.GetJson(const AUrl: string): TJSONValue;
var
  LHttp: THTTPClient;
  LResp: IHTTPResponse;
begin
  LHttp := THTTPClient.Create;
  try
    LHttp.ConnectionTimeout := 8000;
    LHttp.ResponseTimeout := 10000;
    LHttp.Accept := 'application/json';

    LResp := LHttp.Get(AUrl);

    case LResp.StatusCode of
      200: ;
      400: raise EFipeGatewayException.Create('Parâmetros ou tabela de referência inválidos.');
      404: raise EFipeGatewayException.Create('Veículo ou código FIPE não encontrado.');
    else
      raise EFipeGatewayException.CreateFmt(
        'Não foi possível consultar a BrasilAPI no momento (HTTP %d).',
        [LResp.StatusCode]
      );
    end;

    Result := TJSONObject.ParseJSONValue(LResp.ContentAsString(TEncoding.UTF8));
    if not Assigned(Result) then
      raise EFipeGatewayException.Create('A BrasilAPI retornou uma resposta inválida.');
  finally
    LHttp.Free;
  end;
end;

function TBrasilApiFipeGateway.MapearDetalhes(const AJson: TJSONObject;
  const ACodigoFallback: string): TDadosFipe;
begin
  Result := Default(TDadosFipe);
  Result.CodigoFipe    := AJson.GetValue<string>('codigoFipe', ACodigoFallback);
  Result.Marca         := AJson.GetValue<string>('marca', '');
  Result.Modelo        := AJson.GetValue<string>('modelo', '');
  Result.AnoModelo     := AJson.GetValue<Integer>('anoModelo', 0);
  Result.Combustivel   := AJson.GetValue<string>('combustivel', '');
  Result.Valor         := ParseMoeda(AJson.GetValue<string>('valor', '0'));
  Result.MesReferencia := Trim(AJson.GetValue<string>('mesReferencia', ''));
end;

function TBrasilApiFipeGateway.ListarTabelasReferencia: TArray<TTabelaReferenciaFipe>;
var
  LJsonVal: TJSONValue;
  LLista: TJSONArray;
  LItem: TJSONObject;
  I: Integer;
begin
  LJsonVal := GetJson(MontarUrl('/tabelas/v1'));
  try
    if not (LJsonVal is TJSONArray) then
      raise EFipeGatewayException.Create('Formato inesperado ao listar tabelas de referência.');

    LLista := TJSONArray(LJsonVal);
    SetLength(Result, LLista.Count);

    for I := 0 to LLista.Count - 1 do
    begin
      LItem := LLista.Items[I] as TJSONObject;
      Result[I].Codigo := LItem.GetValue<Integer>('codigo', 0);
      Result[I].Mes    := Trim(LItem.GetValue<string>('mes', ''));
    end;
  finally
    LJsonVal.Free;
  end;
end;

function TBrasilApiFipeGateway.ListarMarcas(const ATipoVeiculo: string): TArray<TMarcaFipe>;
begin
  Result := ListarMarcas(ATipoVeiculo, 0);
end;

function TBrasilApiFipeGateway.ListarMarcas(const ATipoVeiculo: string;
  ATabelaReferencia: Integer): TArray<TMarcaFipe>;
var
  LTipo, LCaminho: string;
  LJsonVal: TJSONValue;
  LLista: TJSONArray;
  LItem: TJSONObject;
  I: Integer;
begin
  LTipo := LowerCase(Trim(ATipoVeiculo));

  if LTipo.IsEmpty then
    LCaminho := '/marcas/v1'
  else
    LCaminho := Format('/marcas/v1/%s', [TNetEncoding.URL.EncodePath(LTipo)]);

  LJsonVal := GetJson(MontarUrl(LCaminho, ATabelaReferencia));
  try
    if not (LJsonVal is TJSONArray) then
      raise EFipeGatewayException.Create('Formato inesperado ao listar marcas FIPE.');

    LLista := TJSONArray(LJsonVal);
    SetLength(Result, LLista.Count);

    for I := 0 to LLista.Count - 1 do
    begin
      LItem := LLista.Items[I] as TJSONObject;
      Result[I].Nome   := LItem.GetValue<string>('nome', '');
      Result[I].Codigo := LItem.GetValue<string>('valor', '');
    end;
  finally
    LJsonVal.Free;
  end;
end;

function TBrasilApiFipeGateway.ListarModelos(const ATipoVeiculo, ACodigoMarca: string;
  ATabelaReferencia: Integer): TArray<TModeloFipe>;
var
  LCaminho: string;
  LJsonVal: TJSONValue;
  LLista: TJSONArray;
  LItem: TJSONObject;
  I: Integer;
begin
  LCaminho := Format('/veiculos/v1/%s/%s', [
    TNetEncoding.URL.EncodePath(LowerCase(Trim(ATipoVeiculo))),
    TNetEncoding.URL.EncodePath(Trim(ACodigoMarca))
  ]);

  LJsonVal := GetJson(MontarUrl(LCaminho, ATabelaReferencia));
  try
    if not (LJsonVal is TJSONArray) then
      raise EFipeGatewayException.Create('Formato inesperado ao listar modelos FIPE.');

    LLista := TJSONArray(LJsonVal);
    SetLength(Result, LLista.Count);

    for I := 0 to LLista.Count - 1 do
    begin
      LItem := LLista.Items[I] as TJSONObject;
      Result[I].Modelo := LItem.GetValue<string>('modelo', '');
      Result[I].Codigo := LItem.GetValue<string>('valor', '');
    end;
  finally
    LJsonVal.Free;
  end;
end;

function TBrasilApiFipeGateway.ListarAnos(const ATipoVeiculo, ACodigoMarca,
  ACodigoModelo: string; ATabelaReferencia: Integer): TArray<TAnoFipe>;
var
  LCaminho: string;
  LJsonVal: TJSONValue;
  LLista: TJSONArray;
  LItem: TJSONObject;
  I: Integer;
begin
  LCaminho := Format('/anos/v1/%s/%s/%s', [
    TNetEncoding.URL.EncodePath(LowerCase(Trim(ATipoVeiculo))),
    TNetEncoding.URL.EncodePath(Trim(ACodigoMarca)),
    TNetEncoding.URL.EncodePath(Trim(ACodigoModelo))
  ]);

  LJsonVal := GetJson(MontarUrl(LCaminho, ATabelaReferencia));
  try
    if not (LJsonVal is TJSONArray) then
      raise EFipeGatewayException.Create('Formato inesperado ao listar anos FIPE.');

    LLista := TJSONArray(LJsonVal);
    SetLength(Result, LLista.Count);

    for I := 0 to LLista.Count - 1 do
    begin
      LItem := LLista.Items[I] as TJSONObject;
      Result[I].Nome   := LItem.GetValue<string>('nome', '');
      Result[I].Codigo := LItem.GetValue<string>('valor', '');
    end;
  finally
    LJsonVal.Free;
  end;
end;

function TBrasilApiFipeGateway.ConsultarDetalhes(const ATipoVeiculo, ACodigoMarca,
  ACodigoModelo, ACodigoAno: string; ATabelaReferencia: Integer): TDadosFipe;
var
  LCaminho: string;
  LJsonVal: TJSONValue;
begin
  LCaminho := Format('/detalhes/v1/%s/%s/%s/%s', [
    TNetEncoding.URL.EncodePath(LowerCase(Trim(ATipoVeiculo))),
    TNetEncoding.URL.EncodePath(Trim(ACodigoMarca)),
    TNetEncoding.URL.EncodePath(Trim(ACodigoModelo)),
    TNetEncoding.URL.EncodePath(Trim(ACodigoAno))
  ]);

  LJsonVal := GetJson(MontarUrl(LCaminho, ATabelaReferencia));
  try
    if not (LJsonVal is TJSONObject) then
      raise EFipeGatewayException.Create('Formato inesperado nos detalhes do veículo FIPE.');

    Result := MapearDetalhes(TJSONObject(LJsonVal));
  finally
    LJsonVal.Free;
  end;
end;

function TBrasilApiFipeGateway.ConsultarPrecoPorCodigoFipe(const ACodigoFipe: string;
  AAnoModelo: Integer): TDadosFipe;
begin
  Result := ConsultarPrecoPorCodigoFipe(ACodigoFipe, AAnoModelo, 0);
end;

function TBrasilApiFipeGateway.ConsultarPrecoPorCodigoFipe(const ACodigoFipe: string;
  AAnoModelo, ATabelaReferencia: Integer): TDadosFipe;
var
  LCaminho: string;
  LJsonVal: TJSONValue;
  LLista: TJSONArray;
  LItem, LEscolhido: TJSONObject;
  I: Integer;
begin
  LCaminho := Format('/preco/v1/%s', [TNetEncoding.URL.EncodePath(LimparCodigoFipe(ACodigoFipe))]);

  LJsonVal := GetJson(MontarUrl(LCaminho, ATabelaReferencia));
  try
    if not (LJsonVal is TJSONArray) then
      raise EFipeGatewayException.Create('Formato inesperado retornado pela BrasilAPI.');

    LLista := TJSONArray(LJsonVal);
    if LLista.Count = 0 then
      raise EFipeGatewayException.Create('Nenhum registro FIPE encontrado para esse código.');

    LEscolhido := LLista.Items[0] as TJSONObject;

    if AAnoModelo > 0 then
    begin
      for I := 0 to LLista.Count - 1 do
      begin
        LItem := LLista.Items[I] as TJSONObject;
        if LItem.GetValue<Integer>('anoModelo', 0) = AAnoModelo then
        begin
          LEscolhido := LItem;
          Break;
        end;
      end;
    end;

    Result := MapearDetalhes(LEscolhido, ACodigoFipe);
  finally
    LJsonVal.Free;
  end;
end;

function TBrasilApiFipeGateway.DescobrirFipePorVeiculo(const AMarca, AModelo: string;
  AAnoModelo: Integer; const ACombustivel, ATipoVeiculo: string;
  ATabelaReferencia: Integer): TDadosFipe;
var
  LMarcas: TArray<TMarcaFipe>;
  LModelos: TArray<TModeloFipe>;
  LAnos: TArray<TAnoFipe>;
  LCodigoMarca, LCodigoModelo, LCodigoAno, LAnoStr: string;
  LMarca: TMarcaFipe;
  LModelo: TModeloFipe;
  LAno: TAnoFipe;
begin
  LMarcas := ListarMarcas(ATipoVeiculo, ATabelaReferencia);
  for LMarca in LMarcas do
  begin
    if TextoCorresponde(LMarca.Nome, AMarca) then
    begin
      LCodigoMarca := LMarca.Codigo;
      Break;
    end;
  end;

  if LCodigoMarca.IsEmpty then
    raise EFipeGatewayException.CreateFmt('Marca "%s" não localizada na tabela FIPE.', [AMarca]);

  LModelos := ListarModelos(ATipoVeiculo, LCodigoMarca, ATabelaReferencia);
  for LModelo in LModelos do
  begin
    if TextoCorresponde(LModelo.Modelo, AModelo) then
    begin
      LCodigoModelo := LModelo.Codigo;
      Break;
    end;
  end;

  if LCodigoModelo.IsEmpty then
    raise EFipeGatewayException.CreateFmt('Modelo "%s" não encontrado para a marca %s.', [AModelo, AMarca]);

  LAnos := ListarAnos(ATipoVeiculo, LCodigoMarca, LCodigoModelo, ATabelaReferencia);
  LAnoStr := IntToStr(AAnoModelo);

  for LAno in LAnos do
  begin
    if LAno.Nome.StartsWith(LAnoStr) then
    begin
      if ACombustivel.IsEmpty or TextoCorresponde(LAno.Nome, ACombustivel) then
      begin
        LCodigoAno := LAno.Codigo;
        Break;
      end;

      if LCodigoAno.IsEmpty then
        LCodigoAno := LAno.Codigo;
    end;
  end;

  if LCodigoAno.IsEmpty then
    raise EFipeGatewayException.CreateFmt('Ano %d não disponível para %s %s.', [AAnoModelo, AMarca, AModelo]);

  Result := ConsultarDetalhes(ATipoVeiculo, LCodigoMarca, LCodigoModelo, LCodigoAno, ATabelaReferencia);
end;

end.