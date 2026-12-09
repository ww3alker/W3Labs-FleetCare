unit FleetCare.Infra.Persistence.SchemaBuilder;

interface

uses
FleetCare.Infra.Persistence.Conexao;
type
TSQLiteSchemaBuilder = class
public class procedure CriarTabelasSeNaoExistirem(AConexao: TConexaoFireDAC);
end;

implementation
class procedure TSQLiteSchemaBuilder.CriarTabelasSeNaoExistirem(AConexao: TConexaoFireDAC);
begin
  AConexao.Connection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS veiculos (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    '  placa TEXT NOT NULL UNIQUE, ' +
    '  marca TEXT NOT NULL, ' +
    '  modelo TEXT NOT NULL, ' +
    '  ano_modelo INTEGER NOT NULL, ' +
    '  codigo_fipe TEXT, ' +
    '  valor_fipe REAL DEFAULT 0, ' +
    '  mes_referencia_fipe TEXT, ' +
    '  km_atual INTEGER NOT NULL DEFAULT 0' +
    ');');

  AConexao.Connection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS planos_manutencao (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    '  veiculo_id INTEGER NOT NULL, ' +
    '  descricao TEXT NOT NULL, ' +
    '  intervalo_km INTEGER NOT NULL, ' +
    '  intervalo_dias INTEGER NOT NULL, ' +
    '  ultima_execucao_km INTEGER NOT NULL, ' +
    '  ultima_execucao_data TEXT NOT NULL, ' +
    '  FOREIGN KEY (veiculo_id) REFERENCES veiculos(id) ON DELETE CASCADE' +
    ');');

  AConexao.Connection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS registros_odometro (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    '  veiculo_id INTEGER NOT NULL, ' +
    '  data_leitura TEXT NOT NULL, ' +
    '  quilometragem INTEGER NOT NULL, ' +
    '  observacao TEXT, ' +
    '  FOREIGN KEY (veiculo_id) REFERENCES veiculos(id) ON DELETE CASCADE' +
    ');');
end;

end.
