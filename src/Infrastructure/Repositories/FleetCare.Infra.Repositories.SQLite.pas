unit FleetCare.Infra.Repositories.SQLite;

interface

uses
  System.SysUtils,
  System.DateUtils,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Stan.Param,
  FireDAC.Comp.Client,
  FleetCare.Domain.Entities,
  FleetCare.Domain.ValueObjects,
  FleetCare.Domain.Repositories,
  FleetCare.Infra.Persistence.Conexao;

type
  TVeiculoRepositorySQLite = class(TInterfacedObject, IVeiculoRepository)
  private
    FConexao: TConexaoFireDAC;
    function MapearVeiculo(AQuery: TFDQuery): TVeiculo;
    procedure CarregarAgregados(AVeiculo: TVeiculo);
    procedure SalvarPlanos(AVeiculo: TVeiculo);
    procedure SalvarRegistrosOdometro(AVeiculo: TVeiculo);
  public
    constructor Create(AConexao: TConexaoFireDAC);

    procedure Salvar(AVeiculo: TVeiculo);
    function BuscarPorId(AId: Integer): TVeiculo;
    function BuscarPorPlaca(const APlaca: TPlaca): TVeiculo;
    function ListarTodos: TObjectList<TVeiculo>;
    function ExistePlaca(const APlaca: TPlaca): Boolean;
    procedure Excluir(AId: Integer);
  end;

implementation

{ TVeiculoRepositorySQLite }

constructor TVeiculoRepositorySQLite.Create(AConexao: TConexaoFireDAC);
begin
  inherited Create;
  FConexao := AConexao;
end;

function TVeiculoRepositorySQLite.MapearVeiculo(AQuery: TFDQuery): TVeiculo;
begin
  Result := TVeiculo.Create(
    TPlaca.Criar(AQuery.FieldByName('placa').AsString),
    AQuery.FieldByName('marca').AsString,
    AQuery.FieldByName('modelo').AsString,
    AQuery.FieldByName('ano_modelo').AsInteger,
    TQuilometragem.Criar(AQuery.FieldByName('km_atual').AsInteger),
    AQuery.FieldByName('codigo_fipe').AsString,
    AQuery.FieldByName('valor_fipe').AsCurrency,
    AQuery.FieldByName('mes_referencia_fipe').AsString,
    AQuery.FieldByName('id').AsInteger
  );
end;

procedure TVeiculoRepositorySQLite.CarregarAgregados(AVeiculo: TVeiculo);
var
  LQry: TFDQuery;
  LPlano: TPlanoManutencao;
  LReg: TRegistroOdometro;
begin
  LQry := FConexao.CriarQuery;
  try
    // Carrega planos de manutenção
    LQry.SQL.Text := 'SELECT * FROM planos_manutencao WHERE veiculo_id = :vid ORDER BY id';
    LQry.ParamByName('vid').AsInteger := AVeiculo.Id;
    LQry.Open;

    while not LQry.Eof do
    begin
      LPlano := TPlanoManutencao.Create(
        AVeiculo.Id,
        LQry.FieldByName('descricao').AsString,
        LQry.FieldByName('intervalo_km').AsInteger,
        LQry.FieldByName('intervalo_dias').AsInteger,
        TQuilometragem.Criar(LQry.FieldByName('ultima_execucao_km').AsInteger),
        ISO8601ToDate(LQry.FieldByName('ultima_execucao_data').AsString, False),
        LQry.FieldByName('id').AsInteger
      );
      AVeiculo.AdicionarPlano(LPlano);
      LQry.Next;
    end;

    // Carrega histórico de odômetro
    LQry.Close;
    LQry.SQL.Text := 'SELECT * FROM registros_odometro WHERE veiculo_id = :vid ORDER BY id';
    LQry.ParamByName('vid').AsInteger := AVeiculo.Id;
    LQry.Open;

    while not LQry.Eof do
    begin
      LReg := TRegistroOdometro.Create(
        AVeiculo.Id,
        ISO8601ToDate(LQry.FieldByName('data_leitura').AsString, False),
        TQuilometragem.Criar(LQry.FieldByName('quilometragem').AsInteger),
        LQry.FieldByName('observacao').AsString,
        LQry.FieldByName('id').AsInteger
      );
      AVeiculo.AdicionarRegistroHistorico(LReg);
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TVeiculoRepositorySQLite.SalvarPlanos(AVeiculo: TVeiculo);
var
  LQry: TFDQuery;
  LPlano: TPlanoManutencao;
begin
  LQry := FConexao.CriarQuery;
  try
    for LPlano in AVeiculo.Planos do
    begin
      LPlano.VeiculoId := AVeiculo.Id;

      if LPlano.Id = 0 then
      begin
        LQry.SQL.Text :=
          'INSERT INTO planos_manutencao ' +
          '(veiculo_id, descricao, intervalo_km, intervalo_dias, ultima_execucao_km, ultima_execucao_data) ' +
          'VALUES (:vid, :desc, :ikm, :idias, :ukm, :udata)';
        LQry.ParamByName('vid').AsInteger := AVeiculo.Id;
        LQry.ParamByName('desc').AsString := LPlano.Descricao;
        LQry.ParamByName('ikm').AsInteger := LPlano.IntervaloKm;
        LQry.ParamByName('idias').AsInteger := LPlano.IntervaloDias;
        LQry.ParamByName('ukm').AsInteger := LPlano.UltimaExecucaoKm.ValorKm;
        LQry.ParamByName('udata').AsString := DateToISO8601(LPlano.UltimaExecucaoData, False);
        LQry.ExecSQL;

        LPlano.Id := Integer(FConexao.Connection.ExecSQLScalar('SELECT last_insert_rowid()'));
      end
      else
      begin
        LQry.SQL.Text :=
          'UPDATE planos_manutencao ' +
          'SET ultima_execucao_km = :ukm, ultima_execucao_data = :udata ' +
          'WHERE id = :id';
        LQry.ParamByName('ukm').AsInteger := LPlano.UltimaExecucaoKm.ValorKm;
        LQry.ParamByName('udata').AsString := DateToISO8601(LPlano.UltimaExecucaoData, False);
        LQry.ParamByName('id').AsInteger := LPlano.Id;
        LQry.ExecSQL;
      end;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TVeiculoRepositorySQLite.SalvarRegistrosOdometro(AVeiculo: TVeiculo);
var
  LQry: TFDQuery;
  LReg: TRegistroOdometro;
begin
  LQry := FConexao.CriarQuery;
  try
    for LReg in AVeiculo.RegistrosOdometro do
    begin
      if LReg.Id = 0 then
      begin
        LReg.VeiculoId := AVeiculo.Id;
        LQry.SQL.Text :=
          'INSERT INTO registros_odometro (veiculo_id, data_leitura, quilometragem, observacao) ' +
          'VALUES (:vid, :data, :km, :obs)';
        LQry.ParamByName('vid').AsInteger := AVeiculo.Id;
        LQry.ParamByName('data').AsString := DateToISO8601(LReg.DataLeitura, False);
        LQry.ParamByName('km').AsInteger := LReg.Quilometragem.ValorKm;
        LQry.ParamByName('obs').AsString := LReg.Observacao;
        LQry.ExecSQL;

        LReg.Id := Integer(FConexao.Connection.ExecSQLScalar('SELECT last_insert_rowid()'));
      end;
    end;
  finally
    LQry.Free;
  end;
end;

procedure TVeiculoRepositorySQLite.Salvar(AVeiculo: TVeiculo);
var
  LQry: TFDQuery;
begin
  if not Assigned(AVeiculo) then
    Exit;

  FConexao.Connection.StartTransaction;
  try
    LQry := FConexao.CriarQuery;
    try
      if AVeiculo.Id = 0 then
      begin
        LQry.SQL.Text :=
          'INSERT INTO veiculos ' +
          '(placa, marca, modelo, ano_modelo, codigo_fipe, valor_fipe, mes_referencia_fipe, km_atual) ' +
          'VALUES (:placa, :marca, :modelo, :ano, :fipe, :valor, :mes, :km)';
      end
      else
      begin
        LQry.SQL.Text :=
          'UPDATE veiculos SET placa = :placa, marca = :marca, modelo = :modelo, ' +
          'ano_modelo = :ano, codigo_fipe = :fipe, valor_fipe = :valor, ' +
          'mes_referencia_fipe = :mes, km_atual = :km WHERE id = :id';
        LQry.ParamByName('id').AsInteger := AVeiculo.Id;
      end;

      LQry.ParamByName('placa').AsString := AVeiculo.Placa.Valor;
      LQry.ParamByName('marca').AsString := AVeiculo.Marca;
      LQry.ParamByName('modelo').AsString := AVeiculo.Modelo;
      LQry.ParamByName('ano').AsInteger := AVeiculo.AnoModelo;
      LQry.ParamByName('fipe').AsString := AVeiculo.CodigoFipe;
      LQry.ParamByName('valor').AsCurrency := AVeiculo.ValorFipe;
      LQry.ParamByName('mes').AsString := AVeiculo.MesReferenciaFipe;
      LQry.ParamByName('km').AsInteger := AVeiculo.QuilometragemAtual.ValorKm;
      LQry.ExecSQL;

      if AVeiculo.Id = 0 then
        AVeiculo.Id := Integer(FConexao.Connection.ExecSQLScalar('SELECT last_insert_rowid()'));
    finally
      LQry.Free;
    end;

    SalvarPlanos(AVeiculo);
    SalvarRegistrosOdometro(AVeiculo);
    FConexao.Connection.Commit;
  except
    FConexao.Connection.Rollback;
    raise;
  end;
end;

function TVeiculoRepositorySQLite.BuscarPorId(AId: Integer): TVeiculo;
var
  LQry: TFDQuery;
begin
  Result := nil;
  LQry := FConexao.CriarQuery;
  try
    LQry.SQL.Text := 'SELECT * FROM veiculos WHERE id = :id';
    LQry.ParamByName('id').AsInteger := AId;
    LQry.Open;

    if not LQry.IsEmpty then
    begin
      Result := MapearVeiculo(LQry);
      CarregarAgregados(Result);
    end;
  finally
    LQry.Free;
  end;
end;

function TVeiculoRepositorySQLite.BuscarPorPlaca(const APlaca: TPlaca): TVeiculo;
var
  LQry: TFDQuery;
begin
  Result := nil;
  LQry := FConexao.CriarQuery;
  try
    LQry.SQL.Text := 'SELECT * FROM veiculos WHERE placa = :placa';
    LQry.ParamByName('placa').AsString := APlaca.Valor;
    LQry.Open;

    if not LQry.IsEmpty then
    begin
      Result := MapearVeiculo(LQry);
      CarregarAgregados(Result);
    end;
  finally
    LQry.Free;
  end;
end;

function TVeiculoRepositorySQLite.ListarTodos: TObjectList<TVeiculo>;
var
  LQry: TFDQuery;
  LVeiculo: TVeiculo;
begin
  Result := TObjectList<TVeiculo>.Create(True);
  LQry := FConexao.CriarQuery;
  try
    LQry.SQL.Text := 'SELECT * FROM veiculos ORDER BY marca, modelo';
    LQry.Open;

    while not LQry.Eof do
    begin
      LVeiculo := MapearVeiculo(LQry);
      CarregarAgregados(LVeiculo);
      Result.Add(LVeiculo);
      LQry.Next;
    end;
  finally
    LQry.Free;
  end;
end;

function TVeiculoRepositorySQLite.ExistePlaca(const APlaca: TPlaca): Boolean;
var
  LQry: TFDQuery;
begin
  LQry := FConexao.CriarQuery;
  try
    LQry.SQL.Text := 'SELECT COUNT(1) AS total FROM veiculos WHERE placa = :placa';
    LQry.ParamByName('placa').AsString := APlaca.Valor;
    LQry.Open;

    Result := LQry.FieldByName('total').AsInteger > 0;
  finally
    LQry.Free;
  end;
end;

procedure TVeiculoRepositorySQLite.Excluir(AId: Integer);
var
  LQry: TFDQuery;
begin
  LQry := FConexao.CriarQuery;
  try
    LQry.SQL.Text := 'DELETE FROM veiculos WHERE id = :id';
    LQry.ParamByName('id').AsInteger := AId;
    LQry.ExecSQL;
  finally
    LQry.Free;
  end;
end;

end.
