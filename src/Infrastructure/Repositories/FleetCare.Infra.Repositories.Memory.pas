unit FleetCare.Infra.Repositories.Memory;

interface

uses
  System.Generics.Collections,
  FleetCare.Domain.Entities,
  FleetCare.Domain.ValueObjects,
  FleetCare.Domain.Repositories;

type
  TVeiculoRepositoryMemory = class(TInterfacedObject, IVeiculoRepository)
  private
    FStorage: TObjectDictionary<Integer, TVeiculo>;
    FNextId: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Salvar(AVeiculo: TVeiculo);
    function BuscarPorId(AId: Integer): TVeiculo;
    function BuscarPorPlaca(const APlaca: TPlaca): TVeiculo;
    function ListarTodos: TObjectList<TVeiculo>;
    function ExistePlaca(const APlaca: TPlaca): Boolean;
    procedure Excluir(AId: Integer);
  end;

implementation

{ TVeiculoRepositoryMemory }

constructor TVeiculoRepositoryMemory.Create;
begin
  inherited Create;
  FStorage := TObjectDictionary<Integer, TVeiculo>.Create([doOwnsValues]);
  FNextId := 1;
end;

destructor TVeiculoRepositoryMemory.Destroy;
begin
  FStorage.Free;
  inherited;
end;

procedure TVeiculoRepositoryMemory.Salvar(AVeiculo: TVeiculo);
begin
  if not Assigned(AVeiculo) then
    Exit;

  if AVeiculo.Id = 0 then
  begin
    AVeiculo.Id := FNextId;
    Inc(FNextId);
  end;

  FStorage.AddOrSetValue(AVeiculo.Id, AVeiculo.Clonar);
end;

function TVeiculoRepositoryMemory.BuscarPorId(AId: Integer): TVeiculo;
var
  LItem: TVeiculo;
begin
  if FStorage.TryGetValue(AId, LItem) then
    Result := LItem.Clonar
  else
    Result := nil;
end;

function TVeiculoRepositoryMemory.BuscarPorPlaca(const APlaca: TPlaca): TVeiculo;
var
  LItem: TVeiculo;
begin
  Result := nil;

  for LItem in FStorage.Values do
    if LItem.Placa = APlaca then
      Exit(LItem.Clonar);
end;

function TVeiculoRepositoryMemory.ListarTodos: TObjectList<TVeiculo>;
var
  LItem: TVeiculo;
begin
  Result := TObjectList<TVeiculo>.Create(True);

  for LItem in FStorage.Values do
    Result.Add(LItem.Clonar);
end;

function TVeiculoRepositoryMemory.ExistePlaca(const APlaca: TPlaca): Boolean;
var
  LItem: TVeiculo;
begin
  Result := False;

  for LItem in FStorage.Values do
    if LItem.Placa = APlaca then
      Exit(True);
end;

procedure TVeiculoRepositoryMemory.Excluir(AId: Integer);
begin
  FStorage.Remove(AId);
end;

end.
