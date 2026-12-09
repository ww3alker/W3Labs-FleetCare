object frmCadastroVeiculo: TfrmCadastroVeiculo
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Cadastrar Ve'#237'culo'
  ClientHeight = 320
  ClientWidth = 420
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  TextHeight = 15
  object lblValorFipe: TLabel
    Left = 24
    Top = 216
    Width = 372
    Height = 15
    Caption = 'FIPE: N'#227'o consultada'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object edtPlaca: TEdit
    Left = 24
    Top = 24
    Width = 170
    Height = 23
    CharCase = ecUpperCase
    TabOrder = 0
    TextHint = 'Placa (ex: ABC1D23)'
  end
  object edtCodigoFipe: TEdit
    Left = 24
    Top = 64
    Width = 240
    Height = 23
    TabOrder = 1
    TextHint = 'C'#243'digo FIPE (ex: 001004-9)'
  end
  object btnBuscarFipe: TButton
    Left = 276
    Top = 63
    Width = 120
    Height = 25
    Caption = 'Consultar FIPE'
    TabOrder = 2
    OnClick = btnBuscarFipeClick
  end
  object edtMarca: TEdit
    Left = 24
    Top = 104
    Width = 180
    Height = 23
    TabOrder = 3
    TextHint = 'Marca'
  end
  object edtModelo: TEdit
    Left = 216
    Top = 104
    Width = 180
    Height = 23
    TabOrder = 4
    TextHint = 'Modelo'
  end
  object edtAno: TEdit
    Left = 24
    Top = 144
    Width = 180
    Height = 23
    NumbersOnly = True
    TabOrder = 5
    TextHint = 'Ano Modelo'
  end
  object edtKmInicial: TEdit
    Left = 216
    Top = 144
    Width = 180
    Height = 23
    NumbersOnly = True
    TabOrder = 6
    TextHint = 'Quilometragem Atual (km)'
  end
  object chkPlanoOleo: TCheckBox
    Left = 24
    Top = 184
    Width = 372
    Height = 17
    Caption = 'Criar plano padr'#227'o de troca de '#243'leo (10.000 km / 180 dias)'
    Checked = True
    State = cbChecked
    TabOrder = 7
  end
  object btnSalvar: TButton
    Left = 228
    Top = 268
    Width = 80
    Height = 28
    Caption = 'Salvar'
    Default = True
    TabOrder = 8
    OnClick = btnSalvarClick
  end
  object btnCancelar: TButton
    Left = 316
    Top = 268
    Width = 80
    Height = 28
    Cancel = True
    Caption = 'Cancelar'
    TabOrder = 9
    OnClick = btnCancelarClick
  end
end