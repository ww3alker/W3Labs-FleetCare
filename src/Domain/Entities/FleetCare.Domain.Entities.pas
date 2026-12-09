unit FleetCare.Domain.Entities;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FleetCare.Domain.ValueObjects;

type
  TRegistroOdometro = class
  private
    FId: Integer;
    FVeiculoId: Integer;
    FDataLeitura: TDateTime;
    FQuilometragem: TQuilometragem;
    FObservacao: string;
  public
    constructor Create(AVeiculoId: Integer; ADataLeitura: TDateTime;
      const AQuilometragem: TQuilometragem; const AObservacao: string = '';
      AId: Integer = 0);
    function Clonar: TRegistroOdometro;

    property Id: Integer read FId write FId;
    property VeiculoId: Integer read FVeiculoId write FVeiculoId;
    property DataLeitura: TDateTime read FDataLeitura;
    property Quilometragem: TQuilometragem read FQuilometragem;
    property Observacao: string read FObservacao;
  end;

  TPlanoManutencao = class
  private
    FId: Integer;
    FVeiculoId: Integer;
    FDescricao: string;
    FIntervaloKm: Integer;
    FIntervaloDias: Integer;
    FUltimaExecucaoKm: TQuilometragem;
    FUltimaExecucaoData: TDateTime;
  public
    constructor Create(AVeiculoId: Integer; const ADescricao: string;
      AIntervaloKm, AIntervaloDias: Integer;
      const AUltimaExecucaoKm: TQuilometragem; AUltimaExecucaoData: TDateTime;
      AId: Integer = 0);
    procedure RegistrarExecucao(const AKmAtual: TQuilometragem; AData: TDateTime);
    function Clonar: TPlanoManutencao;

    property Id: Integer read FId write FId;
    property VeiculoId: Integer read FVeiculoId write FVeiculoId;
    property Descricao: string read FDescricao;
    property IntervaloKm: Integer read FIntervaloKm;
    property IntervaloDias: Integer read FIntervaloDias;
    property UltimaExecucaoKm: TQuilometragem read FUltimaExecucaoKm;
    property UltimaExecucaoData: TDateTime read FUltimaExecucaoData;
  end;

  TVeiculo = class
  private
    FId: Integer;
    FPlaca: TPlaca;
    FMarca: string;
    FModelo: string;
    FAnoModelo: Integer;
    FCodigoFipe: string;
    FValorFipe: Currency;
    FMesReferenciaFipe: string;
    FQuilometragemAtual: TQuilometragem;
    FPlanos: TObjectList<TPlanoManutencao>;
    FRegistrosOdometro: TObjectList<TRegistroOdometro>;
  public
    constructor Create(const APlaca: TPlaca; const AMarca, AModelo: string;
      AAnoModelo: Integer; const AKmInicial: TQuilometragem;
      const ACodigoFipe: string = ''; AValorFipe: Currency = 0;
      const AMesReferenciaFipe: string = ''; AId: Integer = 0);
    destructor Destroy; override;

    procedure AtualizarDadosFipe(const ACodigoFipe, AMarca, AModelo: string;
      AAnoModelo: Integer; AValorFipe: Currency; const AMesReferencia: string);
    function RegistrarNovaLeituraOdometro(const ANovaKm: TQuilometragem;
      ADataLeitura: TDateTime; const AObservacao: string = ''): TRegistroOdometro;
    procedure AdicionarPlano(APlano: TPlanoManutencao);
    procedure AdicionarRegistroHistorico(ARegistro: TRegistroOdometro);
    function Clonar: TVeiculo;

    property Id: Integer read FId write FId;
    property Placa: TPlaca read FPlaca;
    property Marca: string read FMarca;
    property Modelo: string read FModelo;
    property AnoModelo: Integer read FAnoModelo;
    property CodigoFipe: string read FCodigoFipe;
    property ValorFipe: Currency read FValorFipe;
    property MesReferenciaFipe: string read FMesReferenciaFipe;
    property QuilometragemAtual: TQuilometragem read FQuilometragemAtual;
    property Planos: TObjectList<TPlanoManutencao> read FPlanos;
    property RegistrosOdometro: TObjectList<TRegistroOdometro> read FRegistrosOdometro;
  end;

implementation

{ TRegistroOdometro }

constructor TRegistroOdometro.Create(AVeiculoId: Integer; ADataLeitura: TDateTime;
  const AQuilometragem: TQuilometragem; const AObservacao: string; AId: Integer);
begin
  inherited Create;
  FId := AId;
  FVeiculoId := AVeiculoId;
  FDataLeitura := ADataLeitura;
  FQuilometragem := AQuilometragem;
  FObservacao := Trim(AObservacao);
end;

function TRegistroOdometro.Clonar: TRegistroOdometro;
begin
  Result := TRegistroOdometro.Create(
    FVeiculoId, FDataLeitura, FQuilometragem, FObservacao, FId
  );
end;

{ TPlanoManutencao }

constructor TPlanoManutencao.Create(AVeiculoId: Integer; const ADescricao: string;
  AIntervaloKm, AIntervaloDias: Integer;
  const AUltimaExecucaoKm: TQuilometragem; AUltimaExecucaoData: TDateTime;
  AId: Integer);
begin
  inherited Create;

  if Trim(ADescricao) = '' then
    raise EDomainValidationException.Create('Informe a descrição do plano de manutenção.');

  if (AIntervaloKm <= 0) and (AIntervaloDias <= 0) then
    raise EDomainValidationException.Create('Informe um intervalo em KM ou em dias maior que zero.');

  FId := AId;
  FVeiculoId := AVeiculoId;
  FDescricao := Trim(ADescricao);
  FIntervaloKm := AIntervaloKm;
  FIntervaloDias := AIntervaloDias;
  FUltimaExecucaoKm := AUltimaExecucaoKm;
  FUltimaExecucaoData := AUltimaExecucaoData;
end;

procedure TPlanoManutencao.RegistrarExecucao(const AKmAtual: TQuilometragem;
  AData: TDateTime);
begin
  if AKmAtual < FUltimaExecucaoKm then
    raise EDomainValidationException.Create(
      'A quilometragem de execução não pode ser menor que a anterior.'
    );

  FUltimaExecucaoKm := AKmAtual;
  FUltimaExecucaoData := AData;
end;

function TPlanoManutencao.Clonar: TPlanoManutencao;
begin
  Result := TPlanoManutencao.Create(
    FVeiculoId, FDescricao, FIntervaloKm, FIntervaloDias,
    FUltimaExecucaoKm, FUltimaExecucaoData, FId
  );
end;

{ TVeiculo }

constructor TVeiculo.Create(const APlaca: TPlaca; const AMarca, AModelo: string;
  AAnoModelo: Integer; const AKmInicial: TQuilometragem;
  const ACodigoFipe: string; AValorFipe: Currency;
  const AMesReferenciaFipe: string; AId: Integer);
begin
  inherited Create;

  if Trim(AMarca) = '' then
    raise EDomainValidationException.Create('A marca do veículo é obrigatória.');

  if Trim(AModelo) = '' then
    raise EDomainValidationException.Create('O modelo do veículo é obrigatório.');

  if (AAnoModelo < 1950) or (AAnoModelo > 2030) then
    raise EDomainValidationException.Create('Ano do modelo inválido.');

  FId := AId;
  FPlaca := APlaca;
  FMarca := Trim(AMarca);
  FModelo := Trim(AModelo);
  FAnoModelo := AAnoModelo;
  FCodigoFipe := Trim(ACodigoFipe);
  FValorFipe := AValorFipe;
  FMesReferenciaFipe := Trim(AMesReferenciaFipe);
  FQuilometragemAtual := AKmInicial;
  FPlanos := TObjectList<TPlanoManutencao>.Create(True);
  FRegistrosOdometro := TObjectList<TRegistroOdometro>.Create(True);
end;

destructor TVeiculo.Destroy;
begin
  FRegistrosOdometro.Free;
  FPlanos.Free;
  inherited;
end;

procedure TVeiculo.AtualizarDadosFipe(const ACodigoFipe, AMarca, AModelo: string;
  AAnoModelo: Integer; AValorFipe: Currency; const AMesReferencia: string);
begin
  FCodigoFipe := Trim(ACodigoFipe);

  if Trim(AMarca) <> '' then
    FMarca := Trim(AMarca);

  if Trim(AModelo) <> '' then
    FModelo := Trim(AModelo);

  if AAnoModelo >= 1950 then
    FAnoModelo := AAnoModelo;

  FValorFipe := AValorFipe;
  FMesReferenciaFipe := Trim(AMesReferencia);
end;

function TVeiculo.RegistrarNovaLeituraOdometro(const ANovaKm: TQuilometragem;
  ADataLeitura: TDateTime; const AObservacao: string): TRegistroOdometro;
begin
  if ANovaKm < FQuilometragemAtual then
    raise EDomainValidationException.CreateFmt(
      'Leitura inválida: a nova quilometragem (%d km) é inferior à atual (%d km).',
      [ANovaKm.ValorKm, FQuilometragemAtual.ValorKm]
    );

  FQuilometragemAtual := ANovaKm;
  Result := TRegistroOdometro.Create(FId, ADataLeitura, ANovaKm, AObservacao);
  FRegistrosOdometro.Add(Result);
end;

procedure TVeiculo.AdicionarPlano(APlano: TPlanoManutencao);
begin
  APlano.VeiculoId := FId;
  FPlanos.Add(APlano);
end;

procedure TVeiculo.AdicionarRegistroHistorico(ARegistro: TRegistroOdometro);
begin
  ARegistro.VeiculoId := FId;
  FRegistrosOdometro.Add(ARegistro);
end;

function TVeiculo.Clonar: TVeiculo;
var
  LPlano: TPlanoManutencao;
  LRegistro: TRegistroOdometro;
begin
  Result := TVeiculo.Create(
    FPlaca, FMarca, FModelo, FAnoModelo, FQuilometragemAtual,
    FCodigoFipe, FValorFipe, FMesReferenciaFipe, FId
  );

  for LPlano in FPlanos do
    Result.Planos.Add(LPlano.Clonar);

  for LRegistro in FRegistrosOdometro do
    Result.RegistrosOdometro.Add(LRegistro.Clonar);
end;

end.
