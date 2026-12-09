unit FleetCare.Application.DTOs;

interface

type
  TCadastrarVeiculoInputDTO = record
    Placa: string;
    Marca: string;
    Modelo: string;
    AnoModelo: Integer;
    KmInicial: Integer;
    CodigoFipe: string;
    ConsultarFipeAutomaticamente: Boolean;
    CriarPlanoPadraoTrocaOleo: Boolean;
  end;

  TVeiculoResumoDTO = record
    Id: Integer;
    PlacaFormatada: string;
    DescricaoCompleta: string;
    CodigoFipe: string;
    ValorFipeFormatado: string;
    KmAtual: Integer;
    StatusManutencaoTexto: string;
    AlertaCritico: Boolean;
  end;

implementation

end.