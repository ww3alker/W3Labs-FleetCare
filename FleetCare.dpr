program FleetCare;

uses
  Vcl.Forms,
  System.SysUtils,
  System.IOUtils,
  FleetCare.Application.DTOs in 'src\Application\DTOs\FleetCare.Application.DTOs.pas',
  FleetCare.Application.UseCases in 'src\Application\UseCases\FleetCare.Application.UseCases.pas',
  FleetCare.Domain.Entities in 'src\Domain\Entities\FleetCare.Domain.Entities.pas',
  FleetCare.Domain.Repositories in 'src\Domain\Repositories\FleetCare.Domain.Repositories.pas',
  FleetCare.Domain.Services in 'src\Domain\Services\FleetCare.Domain.Services.pas',
  FleetCare.Domain.ValueObjects in 'src\Domain\ValueObjects\FleetCare.Domain.ValueObjects.pas',
  FleetCare.Infra.External.BrasilApiFipe in 'src\Infrastructure\External\FleetCare.Infra.External.BrasilApiFipe.pas',
  FleetCare.Infra.Persistence.Conexao in 'src\Infrastructure\Persistence\FleetCare.Infra.Persistence.Conexao.pas',
  FleetCare.Infra.Persistence.SchemaBuilder in 'src\Infrastructure\Persistence\FleetCare.Infra.Persistence.SchemaBuilder.pas',
  FleetCare.Infra.Repositories.Memory in 'src\Infrastructure\Repositories\FleetCare.Infra.Repositories.Memory.pas',
  FleetCare.Infra.Repositories.SQLite in 'src\Infrastructure\Repositories\FleetCare.Infra.Repositories.SQLite.pas',
  FleetCare.Presentation.Controllers.Principal in 'src\Presentation\Controllers\FleetCare.Presentation.Controllers.Principal.pas',
  FleetCare.Presentation.Forms.CadastroVeiculo in 'src\Presentation\Forms\FleetCare.Presentation.Forms.CadastroVeiculo.pas' {frmCadastroVeiculo},
  FleetCare.Presentation.Forms.Principal in 'src\Presentation\Forms\FleetCare.Presentation.Forms.Principal.pas' {frmPrincipal};

{$R *.res}

var
  LConexao: TConexaoFireDAC;
  LRepoVeiculo: IVeiculoRepository;
  LFipeGateway: IFipeGateway;
  LCalculadora: TCalculadoraManutencaoService;
  LListarUC: TListarVeiculosResumoUseCase;
  LCadastrarUC: TCadastrarVeiculoUseCase;
  LOdometroUC: TRegistrarLeituraOdometroUseCase;
  LController: TPrincipalController;
  LFrmPrincipal: TfrmPrincipal;
  LCaminhoDb: string;
begin
  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;

  LCaminhoDb := TPath.Combine(ExtractFilePath(ParamStr(0)), 'fleetcare.db');
  LConexao := TConexaoFireDAC.Create(LCaminhoDb);
  try
    TSQLiteSchemaBuilder.CriarTabelasSeNaoExistirem(LConexao);

    LRepoVeiculo := TVeiculoRepositorySQLite.Create(LConexao);
    LFipeGateway := TBrasilApiFipeGateway.Create;
    LCalculadora := TCalculadoraManutencaoService.Create(1000, 15);
    LListarUC := TListarVeiculosResumoUseCase.Create(LRepoVeiculo, LCalculadora);
    LCadastrarUC := TCadastrarVeiculoUseCase.Create(LRepoVeiculo, LFipeGateway);
    LOdometroUC := TRegistrarLeituraOdometroUseCase.Create(LRepoVeiculo, LCalculadora);
    try
      Application.CreateForm(TfrmPrincipal, LFrmPrincipal);
      LController := TPrincipalController.Create(
        LFrmPrincipal, LListarUC, LCadastrarUC, LOdometroUC
      );
      LFrmPrincipal.SetController(LController);
      try
        Application.Run;
      finally
        LController.Free;
      end;
    finally
      LOdometroUC.Free;
      LCadastrarUC.Free;
      LListarUC.Free;
      LCalculadora.Free;
    end;
  finally
    LRepoVeiculo := nil;
    LFipeGateway := nil;
    LConexao.Free;
  end;
end.
