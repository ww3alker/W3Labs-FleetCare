unit FleetCare.Presentation.Controllers.Principal;

interface

uses
  FleetCare.Domain.Services,
  FleetCare.Application.DTOs,
  FleetCare.Application.UseCases;

type
  IPrincipalView = interface
    ['{D18F2C90-4A31-4B77-9C65-7E4B0A1D2F88}']
    procedure ExibirVeiculos(const AVeiculos: TArray<TVeiculoResumoDTO>);
    procedure ExibirMensagem(const AMensagem: string);
    procedure ExibirErro(const AErro: string);
  end;

  TPrincipalController = class
  private
    FView: IPrincipalView;
    FListarUseCase: TListarVeiculosResumoUseCase;
    FCadastrarUseCase: TCadastrarVeiculoUseCase;
    FRegistrarOdometroUseCase: TRegistrarLeituraOdometroUseCase;
  public
    constructor Create(const AView: IPrincipalView;
      AListarUseCase: TListarVeiculosResumoUseCase;
      ACadastrarUseCase: TCadastrarVeiculoUseCase;
      ARegistrarOdometroUseCase: TRegistrarLeituraOdometroUseCase);

    procedure CarregarLista;
    function ConsultarFipe(const ACodigoFipe: string; AAnoModelo: Integer;
      out ADados: TDadosFipe): Boolean;
    function SalvarNovoVeiculo(const AInput: TCadastrarVeiculoInputDTO): Boolean;
    procedure RegistrarOdometro(AVeiculoId, ANovaKm: Integer;
      const AObservacao: string);
  end;

implementation

uses
  System.SysUtils;

{ TPrincipalController }

constructor TPrincipalController.Create(const AView: IPrincipalView;
  AListarUseCase: TListarVeiculosResumoUseCase;
  ACadastrarUseCase: TCadastrarVeiculoUseCase;
  ARegistrarOdometroUseCase: TRegistrarLeituraOdometroUseCase);
begin
  inherited Create;
  FView := AView;
  FListarUseCase := AListarUseCase;
  FCadastrarUseCase := ACadastrarUseCase;
  FRegistrarOdometroUseCase := ARegistrarOdometroUseCase;
end;

procedure TPrincipalController.CarregarLista;
var
  LLista: TArray<TVeiculoResumoDTO>;
begin
  try
    LLista := FListarUseCase.Executar;
    FView.ExibirVeiculos(LLista);
  except
    on E: Exception do
      FView.ExibirErro('Falha ao carregar veículos: ' + E.Message);
  end;
end;

function TPrincipalController.ConsultarFipe(const ACodigoFipe: string;
  AAnoModelo: Integer; out ADados: TDadosFipe): Boolean;
begin
  Result := False;
  try
    ADados := FCadastrarUseCase.BuscarDadosFipe(ACodigoFipe, AAnoModelo);
    Result := True;
  except
    on E: Exception do
      FView.ExibirErro(E.Message);
  end;
end;

function TPrincipalController.SalvarNovoVeiculo(
  const AInput: TCadastrarVeiculoInputDTO): Boolean;
begin
  Result := False;
  try
    FCadastrarUseCase.Executar(AInput);
    CarregarLista;
    FView.ExibirMensagem('Veículo cadastrado com sucesso.');
    Result := True;
  except
    on E: Exception do
      FView.ExibirErro(E.Message);
  end;
end;

procedure TPrincipalController.RegistrarOdometro(AVeiculoId, ANovaKm: Integer;
  const AObservacao: string);
var
  LStatus: TStatusManutencao;
begin
  try
    LStatus := FRegistrarOdometroUseCase.Executar(AVeiculoId, ANovaKm, AObservacao);
    CarregarLista;

    case LStatus of
      smVencida:
        FView.ExibirMensagem('Leitura registrada! Atenção: este veículo possui manutenção vencida.');
      smProxima:
        FView.ExibirMensagem('Leitura registrada! Aviso: manutenção preventiva próxima.');
      smEmDia:
        FView.ExibirMensagem('Leitura de odômetro registrada com sucesso.');
    end;
  except
    on E: Exception do
      FView.ExibirErro(E.Message);
  end;
end;

end.
