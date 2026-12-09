unit FleetCare.Domain.Services;

interface

uses
  FleetCare.Domain.Entities;
type
  TStatusManutencao = (smEmDia, smProxima, smVencida);

  TDiagnosticoPlano = record
    DescricaoPlano: string;
    Status: TStatusManutencao;
    KmRestantes: Integer;
    DiasRestantes: Integer;
    Motivo: string;
  end;

  TDadosFipe = record
    CodigoFipe: string;
    Marca: string;
    Modelo: string;
    AnoModelo: Integer;
    Combustivel: string;
    Valor: Currency;
    MesReferencia: string;
  end;

  TMarcaFipe = record
    Codigo: string;
    Nome: string;
  end;

  IFipeGateway = interface
    ['{9A1E44D2-3C8B-4A6D-B62E-5C0F9D8B2A11}']
    function ConsultarPrecoPorCodigoFipe(const ACodigoFipe: string; AAnoModelo: Integer = 0): TDadosFipe;
    function ListarMarcas(const ATipoVeiculo: string = 'carros'): TArray<TMarcaFipe>;
  end;

  TCalculadoraManutencaoService = class
  private
    FMargemAlertaKm: Integer;
    FMargemAlertaDias: Integer;
  public
    constructor Create(AMargemAlertaKm: Integer = 1000; AMargemAlertaDias: Integer = 15);
    function AvaliarPlano(const APlano: TPlanoManutencao; AKmAtual: Integer;
      ADataReferencia: TDateTime): TDiagnosticoPlano;
    function AvaliarStatusGeral(const AVeiculo: TVeiculo;
      ADataReferencia: TDateTime): TStatusManutencao;
    function ListarDiagnosticos(const AVeiculo: TVeiculo;
      ADataReferencia: TDateTime): TArray<TDiagnosticoPlano>;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils;

constructor TCalculadoraManutencaoService.Create(AMargemAlertaKm, AMargemAlertaDias: Integer);
begin
  inherited Create;
  FMargemAlertaKm := AMargemAlertaKm;
  FMargemAlertaDias := AMargemAlertaDias;
end;

function TCalculadoraManutencaoService.AvaliarPlano(const APlano: TPlanoManutencao;
  AKmAtual: Integer; ADataReferencia: TDateTime): TDiagnosticoPlano;
var
  LProximoKm: Integer;
  LProximaData: TDateTime;
  LVencidoKm, LVencidoData: Boolean;
  LProximoPorKm, LProximoPorData: Boolean;
begin
  Result.DescricaoPlano := APlano.Descricao;
  Result.KmRestantes := MaxInt;
  Result.DiasRestantes := MaxInt;
  LVencidoKm := False;
  LVencidoData := False;
  LProximoPorKm := False;
  LProximoPorData := False;

  if APlano.IntervaloKm > 0 then
  begin
    LProximoKm := APlano.UltimaExecucaoKm.ValorKm + APlano.IntervaloKm;
    Result.KmRestantes := LProximoKm - AKmAtual;
    LVencidoKm := Result.KmRestantes <= 0;
    LProximoPorKm := (not LVencidoKm) and (Result.KmRestantes <= FMargemAlertaKm);
  end;

  if APlano.IntervaloDias > 0 then
  begin
    LProximaData := IncDay(APlano.UltimaExecucaoData, APlano.IntervaloDias);
    Result.DiasRestantes := DaysBetween(Trunc(ADataReferencia), Trunc(LProximaData));
    if Trunc(ADataReferencia) > Trunc(LProximaData) then
      Result.DiasRestantes := -Result.DiasRestantes;

    LVencidoData := Result.DiasRestantes <= 0;
    LProximoPorData := (not LVencidoData) and (Result.DiasRestantes <= FMargemAlertaDias);
  end;

  if LVencidoKm or LVencidoData then
  begin
    Result.Status := smVencida;
    if LVencidoKm then
      Result.Motivo := Format('Excedido em %d km', [Abs(Result.KmRestantes)])
    else
      Result.Motivo := Format('Vencido há %d dias', [Abs(Result.DiasRestantes)]);
  end
  else if LProximoPorKm or LProximoPorData then
  begin
    Result.Status := smProxima;
    if LProximoPorKm then
      Result.Motivo := Format('Faltam %d km', [Result.KmRestantes])
    else
      Result.Motivo := Format('Faltam %d dias', [Result.DiasRestantes]);
  end
  else
  begin
    Result.Status := smEmDia;
    Result.Motivo := 'Dentro do prazo';
  end;
end;

function TCalculadoraManutencaoService.AvaliarStatusGeral(const AVeiculo: TVeiculo;
  ADataReferencia: TDateTime): TStatusManutencao;
var
  LPlano: TPlanoManutencao;
  LDiag: TDiagnosticoPlano;
begin
  Result := smEmDia;
  for LPlano in AVeiculo.Planos do
  begin
    LDiag := AvaliarPlano(LPlano, AVeiculo.QuilometragemAtual.ValorKm, ADataReferencia);
    if LDiag.Status = smVencida then
      Exit(smVencida);
    if LDiag.Status = smProxima then
      Result := smProxima;
  end;
end;

function TCalculadoraManutencaoService.ListarDiagnosticos(const AVeiculo: TVeiculo;
  ADataReferencia: TDateTime): TArray<TDiagnosticoPlano>;
var
  I: Integer;
begin
  SetLength(Result, AVeiculo.Planos.Count);
  for I := 0 to AVeiculo.Planos.Count - 1 do
    Result[I] := AvaliarPlano(
      AVeiculo.Planos[I],
      AVeiculo.QuilometragemAtual.ValorKm,
      ADataReferencia);
end;

end.
