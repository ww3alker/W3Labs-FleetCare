unit FleetCare.Application.UseCases;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FleetCare.Domain.Entities,
  FleetCare.Domain.ValueObjects,
  FleetCare.Domain.Repositories,
  FleetCare.Domain.Services,
  FleetCare.Application.DTOs;

type
  TCadastrarVeiculoUseCase = class
  private
    FVeiculoRepo: IVeiculoRepository;
    FFipeGateway: IFipeGateway;
  public
    constructor Create(const AVeiculoRepo: IVeiculoRepository;
      const AFipeGateway: IFipeGateway);
    function Executar(const AInput: TCadastrarVeiculoInputDTO): Integer;
    function BuscarDadosFipe(const ACodigoFipe: string;
      AAnoModelo: Integer = 0): TDadosFipe;
  end;

  TRegistrarLeituraOdometroUseCase = class
  private
    FVeiculoRepo: IVeiculoRepository;
    FCalculadora: TCalculadoraManutencaoService;
  public
    constructor Create(const AVeiculoRepo: IVeiculoRepository;
      ACalculadora: TCalculadoraManutencaoService);
    function Executar(AVeiculoId, ANovaKm: Integer;
      const AObservacao: string = ''): TStatusManutencao;
  end;

  TListarVeiculosResumoUseCase = class
  private
    FVeiculoRepo: IVeiculoRepository;
    FCalculadora: TCalculadoraManutencaoService;
  public
    constructor Create(const AVeiculoRepo: IVeiculoRepository;
      ACalculadora: TCalculadoraManutencaoService);
    function Executar: TArray<TVeiculoResumoDTO>;
  end;

implementation

{ TCadastrarVeiculoUseCase }

constructor TCadastrarVeiculoUseCase.Create(const AVeiculoRepo: IVeiculoRepository;
  const AFipeGateway: IFipeGateway);
begin
  inherited Create;
  FVeiculoRepo := AVeiculoRepo;
  FFipeGateway := AFipeGateway;
end;

function TCadastrarVeiculoUseCase.BuscarDadosFipe(const ACodigoFipe: string;
  AAnoModelo: Integer): TDadosFipe;
begin
  if Trim(ACodigoFipe) = '' then
    raise EDomainValidationException.Create('Informe o código FIPE (ex: 001004-9).');

  Result := FFipeGateway.ConsultarPrecoPorCodigoFipe(ACodigoFipe, AAnoModelo);
end;

function TCadastrarVeiculoUseCase.Executar(const AInput: TCadastrarVeiculoInputDTO): Integer;
var
  LPlaca: TPlaca;
  LKm: TQuilometragem;
  LDadosFipe: TDadosFipe;
  LMarca, LModelo, LMesRef: string;
  LAno: Integer;
  LValorFipe: Currency;
  LVeiculo: TVeiculo;
  LPlanoOleo: TPlanoManutencao;
begin
  LPlaca := TPlaca.Criar(AInput.Placa);

  if FVeiculoRepo.ExistePlaca(LPlaca) then
    raise EDomainValidationException.CreateFmt(
      'Já existe um veículo cadastrado com a placa %s.',
      [LPlaca.Formatada]
    );

  LKm := TQuilometragem.Criar(AInput.KmInicial);
  LMarca := AInput.Marca;
  LModelo := AInput.Modelo;
  LAno := AInput.AnoModelo;
  LValorFipe := 0;
  LMesRef := '';

  if AInput.ConsultarFipeAutomaticamente and (Trim(AInput.CodigoFipe) <> '') then
  begin
    LDadosFipe := FFipeGateway.ConsultarPrecoPorCodigoFipe(AInput.CodigoFipe, AInput.AnoModelo);

    if Trim(LMarca) = '' then
      LMarca := LDadosFipe.Marca;

    if Trim(LModelo) = '' then
      LModelo := LDadosFipe.Modelo;

    if LAno <= 0 then
      LAno := LDadosFipe.AnoModelo;

    LValorFipe := LDadosFipe.Valor;
    LMesRef := LDadosFipe.MesReferencia;
  end;

  LVeiculo := TVeiculo.Create(
    LPlaca, LMarca, LModelo, LAno, LKm,
    AInput.CodigoFipe, LValorFipe, LMesRef
  );
  try
    if AInput.CriarPlanoPadraoTrocaOleo then
    begin
      LPlanoOleo := TPlanoManutencao.Create(
        0, 'Troca de Óleo e Filtros', 10000, 180, LKm, Now
      );
      LVeiculo.AdicionarPlano(LPlanoOleo);
    end;

    FVeiculoRepo.Salvar(LVeiculo);
    Result := LVeiculo.Id;
  finally
    LVeiculo.Free;
  end;
end;

{ TRegistrarLeituraOdometroUseCase }

constructor TRegistrarLeituraOdometroUseCase.Create(const AVeiculoRepo: IVeiculoRepository;
  ACalculadora: TCalculadoraManutencaoService);
begin
  inherited Create;
  FVeiculoRepo := AVeiculoRepo;
  FCalculadora := ACalculadora;
end;

function TRegistrarLeituraOdometroUseCase.Executar(AVeiculoId, ANovaKm: Integer;
  const AObservacao: string): TStatusManutencao;
var
  LVeiculo: TVeiculo;
  LKm: TQuilometragem;
begin
  LVeiculo := FVeiculoRepo.BuscarPorId(AVeiculoId);
  if not Assigned(LVeiculo) then
    raise EDomainValidationException.CreateFmt('Veículo ID %d não encontrado.', [AVeiculoId]);

  try
    LKm := TQuilometragem.Criar(ANovaKm);
    LVeiculo.RegistrarNovaLeituraOdometro(LKm, Now, AObservacao);
    FVeiculoRepo.Salvar(LVeiculo);
    Result := FCalculadora.AvaliarStatusGeral(LVeiculo, Now);
  finally
    LVeiculo.Free;
  end;
end;

{ TListarVeiculosResumoUseCase }

constructor TListarVeiculosResumoUseCase.Create(const AVeiculoRepo: IVeiculoRepository;
  ACalculadora: TCalculadoraManutencaoService);
begin
  inherited Create;
  FVeiculoRepo := AVeiculoRepo;
  FCalculadora := ACalculadora;
end;

function TListarVeiculosResumoUseCase.Executar: TArray<TVeiculoResumoDTO>;
var
  LLista: TObjectList<TVeiculo>;
  I: Integer;
  LStatus: TStatusManutencao;
  LVeiculo: TVeiculo;
begin
  LLista := FVeiculoRepo.ListarTodos;
  try
    SetLength(Result, LLista.Count);

    for I := 0 to LLista.Count - 1 do
    begin
      LVeiculo := LLista[I];
      LStatus := FCalculadora.AvaliarStatusGeral(LVeiculo, Now);

      Result[I].Id := LVeiculo.Id;
      Result[I].PlacaFormatada := LVeiculo.Placa.Formatada;
      Result[I].DescricaoCompleta := Format('%s %s (%d)', [
        LVeiculo.Marca, LVeiculo.Modelo, LVeiculo.AnoModelo
      ]);
      Result[I].CodigoFipe := LVeiculo.CodigoFipe;
      Result[I].ValorFipeFormatado := FormatFloat('R$ #,##0.00', LVeiculo.ValorFipe);
      Result[I].KmAtual := LVeiculo.QuilometragemAtual.ValorKm;
      Result[I].AlertaCritico := (LStatus = smVencida);

      case LStatus of
        smEmDia:   Result[I].StatusManutencaoTexto := 'Em dia';
        smProxima: Result[I].StatusManutencaoTexto := 'Manutenção próxima';
        smVencida: Result[I].StatusManutencaoTexto := 'Manutenção vencida';
      end;
    end;
  finally
    LLista.Free;
  end;
end;

end.
