unit FleetCare.Presentation.Forms.Principal;

interface

uses
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ComCtrls,
  Vcl.ExtCtrls,
  FleetCare.Application.DTOs,
  FleetCare.Presentation.Controllers.Principal,
  FleetCare.Presentation.Forms.CadastroVeiculo;

type
  TfrmPrincipal = class(TForm, IPrincipalView)
  private
    pnlTopo: TPanel;
    btnNovoVeiculo: TButton;
    btnRegistrarOdometro: TButton;
    btnAtualizar: TButton;
    lvVeiculos: TListView;
    FController: TPrincipalController;

    procedure InicializarInterface;
    function ObterVeiculoSelecionadoId: Integer;

    procedure FormShow(Sender: TObject);
    procedure btnNovoVeiculoClick(Sender: TObject);
    procedure btnRegistrarOdometroClick(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
    procedure lvVeiculosCustomDrawItem(Sender: TCustomListView; Item: TListItem;
      State: TCustomDrawState; var DefaultDraw: Boolean);
  public
    constructor Create(AOwner: TComponent); overload; override;
    constructor Create(AOwner: TComponent; AController: TPrincipalController); reintroduce; overload;

    procedure SetController(AController: TPrincipalController);
    procedure ExibirVeiculos(const AVeiculos: TArray<TVeiculoResumoDTO>);
    procedure ExibirMensagem(const AMensagem: string);
    procedure ExibirErro(const AErro: string);
  end;

implementation

constructor TfrmPrincipal.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  InicializarInterface;
end;

constructor TfrmPrincipal.Create(AOwner: TComponent; AController: TPrincipalController);
begin
  inherited CreateNew(AOwner);

  if not Assigned(AController) then
    raise EArgumentNilException.Create('Controller principal não informado.');

  FController := AController;
  InicializarInterface;
end;

procedure TfrmPrincipal.SetController(AController: TPrincipalController);
begin
  if not Assigned(AController) then
    raise EArgumentNilException.Create('Controller principal não informado.');

  FController := AController;
  FController.CarregarLista;
end;

procedure TfrmPrincipal.InicializarInterface;
var
  LColuna: TListColumn;
begin
  Caption := 'FleetCare - Gestão de Frota';
  Width := 960;
  Height := 600;
  Position := poScreenCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  OnShow := FormShow;

  pnlTopo := TPanel.Create(Self);
  pnlTopo.Parent := Self;
  pnlTopo.Align := alTop;
  pnlTopo.Height := 52;
  pnlTopo.BevelOuter := bvNone;

  btnNovoVeiculo := TButton.Create(Self);
  btnNovoVeiculo.Parent := pnlTopo;
  btnNovoVeiculo.SetBounds(12, 11, 130, 30);
  btnNovoVeiculo.Caption := 'Novo Veículo';
  btnNovoVeiculo.OnClick := btnNovoVeiculoClick;

  btnRegistrarOdometro := TButton.Create(Self);
  btnRegistrarOdometro.Parent := pnlTopo;
  btnRegistrarOdometro.SetBounds(150, 11, 150, 30);
  btnRegistrarOdometro.Caption := 'Registrar Odômetro';
  btnRegistrarOdometro.OnClick := btnRegistrarOdometroClick;

  btnAtualizar := TButton.Create(Self);
  btnAtualizar.Parent := pnlTopo;
  btnAtualizar.SetBounds(308, 11, 110, 30);
  btnAtualizar.Caption := 'Atualizar';
  btnAtualizar.OnClick := btnAtualizarClick;

  lvVeiculos := TListView.Create(Self);
  lvVeiculos.Parent := Self;
  lvVeiculos.Align := alClient;
  lvVeiculos.ViewStyle := vsReport;
  lvVeiculos.RowSelect := True;
  lvVeiculos.GridLines := True;
  lvVeiculos.ReadOnly := True;
  lvVeiculos.OnCustomDrawItem := lvVeiculosCustomDrawItem;

  LColuna := lvVeiculos.Columns.Add;
  LColuna.Caption := 'Placa';
  LColuna.Width := 110;

  LColuna := lvVeiculos.Columns.Add;
  LColuna.Caption := 'Veículo';
  LColuna.Width := 280;

  LColuna := lvVeiculos.Columns.Add;
  LColuna.Caption := 'Código FIPE';
  LColuna.Width := 110;

  LColuna := lvVeiculos.Columns.Add;
  LColuna.Caption := 'Valor FIPE';
  LColuna.Width := 130;

  LColuna := lvVeiculos.Columns.Add;
  LColuna.Caption := 'Odômetro';
  LColuna.Width := 120;

  LColuna := lvVeiculos.Columns.Add;
  LColuna.Caption := 'Status Manutenção';
  LColuna.Width := 170;
end;

procedure TfrmPrincipal.FormShow(Sender: TObject);
begin
  if Assigned(FController) then
    FController.CarregarLista;
end;

function TfrmPrincipal.ObterVeiculoSelecionadoId: Integer;
begin
  if not Assigned(lvVeiculos.Selected) then
    Exit(0);

  Result := Integer(lvVeiculos.Selected.Data);
end;

procedure TfrmPrincipal.ExibirVeiculos(const AVeiculos: TArray<TVeiculoResumoDTO>);
var
  LItem: TListItem;
  LVeiculo: TVeiculoResumoDTO;
begin
  lvVeiculos.Items.BeginUpdate;
  try
    lvVeiculos.Items.Clear;

    for LVeiculo in AVeiculos do
    begin
      LItem := lvVeiculos.Items.Add;
      LItem.Caption := LVeiculo.PlacaFormatada;
      LItem.Data := Pointer(LVeiculo.Id);
      LItem.SubItems.Add(LVeiculo.DescricaoCompleta);
      LItem.SubItems.Add(LVeiculo.CodigoFipe);
      LItem.SubItems.Add(LVeiculo.ValorFipeFormatado);
      LItem.SubItems.Add(FormatFloat('#,##0', LVeiculo.KmAtual) + ' km');
      LItem.SubItems.Add(LVeiculo.StatusManutencaoTexto);
    end;
  finally
    lvVeiculos.Items.EndUpdate;
  end;
end;

procedure TfrmPrincipal.ExibirMensagem(const AMensagem: string);
begin
  MessageDlg(AMensagem, mtInformation, [mbOK], 0);
end;

procedure TfrmPrincipal.ExibirErro(const AErro: string);
begin
  MessageDlg(AErro, mtError, [mbOK], 0);
end;

procedure TfrmPrincipal.btnNovoVeiculoClick(Sender: TObject);
var
  LFrmCadastro: TfrmCadastroVeiculo;
begin
  LFrmCadastro := TfrmCadastroVeiculo.Create(Self, FController);
  try
    LFrmCadastro.ShowModal;
  finally
    LFrmCadastro.Free;
  end;
end;

procedure TfrmPrincipal.btnRegistrarOdometroClick(Sender: TObject);
var
  LVeiculoId: Integer;
  LKmTexto, LObservacao: string;
  LNovaKm: Integer;
begin
  LVeiculoId := ObterVeiculoSelecionadoId;
  if LVeiculoId <= 0 then
  begin
    ExibirErro('Selecione um veículo na lista antes de registrar a leitura.');
    Exit;
  end;

  LKmTexto := '';
  if not InputQuery('Registrar Odômetro', 'Informe a nova quilometragem (km):', LKmTexto) then
    Exit;

  if not TryStrToInt(Trim(LKmTexto), LNovaKm) then
  begin
    ExibirErro('Quilometragem inválida. Informe apenas números inteiros.');
    Exit;
  end;

  LObservacao := '';
  InputQuery('Registrar Odômetro', 'Observação (opcional):', LObservacao);

  FController.RegistrarOdometro(LVeiculoId, LNovaKm, LObservacao);
end;

procedure TfrmPrincipal.btnAtualizarClick(Sender: TObject);
begin
  if Assigned(FController) then
    FController.CarregarLista;
end;

procedure TfrmPrincipal.lvVeiculosCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if (Item.SubItems.Count >= 5) and
     SameText(Item.SubItems[4], 'Manutenção vencida') then
  begin
    Sender.Canvas.Font.Color := clRed;
    Sender.Canvas.Font.Style := [fsBold];
  end;

  DefaultDraw := True;
end;

end.