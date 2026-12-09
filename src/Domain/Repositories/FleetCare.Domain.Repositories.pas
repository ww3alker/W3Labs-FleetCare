unit FleetCare.Domain.Repositories;

interface

uses
  System.Generics.Collections,
  FleetCare.Domain.Entities,
  FleetCare.Domain.ValueObjects;

type
  IVeiculoRepository = interface
    ['{7F912B4E-5A18-4D90-9F53-0D6B8E3A1C01}']
    procedure Salvar(AVeiculo: TVeiculo);
    function BuscarPorId(AId: Integer): TVeiculo;
    function BuscarPorPlaca(const APlaca: TPlaca): TVeiculo;
    function ListarTodos: TObjectList<TVeiculo>;
    function ExistePlaca(const APlaca: TPlaca): Boolean;
    procedure Excluir(AId: Integer);
  end;

  IManutencaoRepository = interface
    ['{3E6A1C88-91D4-472B-A54F-82B13B7C09E2}']
    procedure SalvarPlano(APlano: TPlanoManutencao);
    function ListarPlanosPorVeiculo(AVeiculoId: Integer): TObjectList<TPlanoManutencao>;
    procedure RegistrarOdometro(ARegistro: TRegistroOdometro);
  end;

implementation

end.
