unit FleetCare.Presentation.Forms.CadastroVeiculo;

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  FleetCare.Domain.Services,
  FleetCare.Application.DTOs,
  FleetCare.Presentation.Controllers.Principal;

type
  TfrmCadastroVeiculo = class(TForm)
    edtPlaca: TEdit;
    edtCodigoFipe: TEdit;
    btnBuscarFipe: TButton;
    edtMarca: TEdit;
    edtModelo: TEdit;
    edtAno: TEdit;
    edtKmInicial: TEdit;
    lblValorFipe: TLabel;
    chkPlanoOleo: TCheckBox;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure btnBuscarFipeClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
  private
    FController: TPrincipalController;
  public
    constructor Create(AOwner: TComponent; AController: TPrincipalController); reintroduce;
  end;

implementation

{$R *.dfm}

{ TfrmCadastroVeiculo }

constructor TfrmCadastroVeiculo.Create(AOwner: TComponent; AController: TPrincipalController);
begin
  inherited Create(AOwner);

  if not Assigned(AController) then
    raise EArgumentNilException.Create('Controller principal não informado ao abrir o cadastro.');

  FController := AController;
  chkPlanoOleo.Checked := True;
end;

procedure TfrmCadastroVeiculo.btnBuscarFipeClick(Sender: TObject);
var
  LDados: TDadosFipe;
  LAno: Integer;
begin
  LAno := StrToIntDef(Trim(edtAno.Text), 0);

  btnBuscarFipe.Enabled := False;
  Screen.Cursor := crHourGlass;
  try
    if FController.ConsultarFipe(edtCodigoFipe.Text, LAno, LDados) then
    begin
      edtMarca.Text := LDados.Marca;
      edtModelo.Text := LDados.Modelo;
      edtAno.Text := IntToStr(LDados.AnoModelo);
      lblValorFipe.Caption := Format('FIPE (%s): %s', [
        LDados.MesReferencia,
        FormatFloat('R$ #,##0.00', LDados.Valor)
      ]);
    end;
  finally
    Screen.Cursor := crDefault;
    btnBuscarFipe.Enabled := True;
  end;
end;

procedure TfrmCadastroVeiculo.btnSalvarClick(Sender: TObject);
var
  LInput: TCadastrarVeiculoInputDTO;
begin
  LInput.Placa := edtPlaca.Text;
  LInput.CodigoFipe := edtCodigoFipe.Text;
  LInput.Marca := edtMarca.Text;
  LInput.Modelo := edtModelo.Text;
  LInput.AnoModelo := StrToIntDef(Trim(edtAno.Text), 0);
  LInput.KmInicial := StrToIntDef(Trim(edtKmInicial.Text), -1);
  LInput.ConsultarFipeAutomaticamente := Trim(edtCodigoFipe.Text) <> '';
  LInput.CriarPlanoPadraoTrocaOleo := chkPlanoOleo.Checked;

  if FController.SalvarNovoVeiculo(LInput) then
    ModalResult := mrOk;
end;

procedure TfrmCadastroVeiculo.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
