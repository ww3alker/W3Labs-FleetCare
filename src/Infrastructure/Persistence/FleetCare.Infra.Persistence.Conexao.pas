unit FleetCare.Infra.Persistence.Conexao;

interface

uses
  System.SysUtils,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Error,
  FireDAC.Stan.Def,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait,
  FireDAC.Phys.Intf,
  FireDAC.Phys,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef,
  FireDAC.Phys.SQLiteWrapper.Stat,
  FireDAC.DApt,
  FireDAC.Comp.Client,
  Data.DB;

type
  TConexaoFireDAC = class
  private
    FConnection: TFDConnection;
    FDriverLink: TFDPhysSQLiteDriverLink;
  public
    constructor Create(const ACaminhoBanco: string);
    destructor Destroy; override;
    function CriarQuery: TFDQuery;

    property Connection: TFDConnection read FConnection;
  end;

implementation

{ TConexaoFireDAC }

constructor TConexaoFireDAC.Create(const ACaminhoBanco: string);
begin
  inherited Create;

  FDriverLink := TFDPhysSQLiteDriverLink.Create(nil);
  FConnection := TFDConnection.Create(nil);
  try
    FConnection.DriverName := 'SQLite';
    FConnection.Params.Values['Database'] := ACaminhoBanco;
    FConnection.Params.Values['LockingMode'] := 'Normal';
    FConnection.Params.Values['Synchronous'] := 'Normal';
    FConnection.Params.Values['OpenMode'] := 'CreateUTF8';
    FConnection.LoginPrompt := False;
    FConnection.Connected := True;

    FConnection.ExecSQL('PRAGMA foreign_keys = ON;');
  except
    FConnection.Free;
    FDriverLink.Free;
    raise;
  end;
end;

destructor TConexaoFireDAC.Destroy;
begin
  FConnection.Free;
  FDriverLink.Free;
  inherited;
end;

function TConexaoFireDAC.CriarQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FConnection;
end;

end.
