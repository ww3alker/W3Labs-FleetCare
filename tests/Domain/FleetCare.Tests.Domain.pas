unit FleetCare.Tests.Domain;

interface

uses
  FleetCare.Domain.ValueObjects,
  FleetCare.Domain.Entities,
  FleetCare.Domain.Services;

type
  [TestFixture]
  TFleetCareDomainTests = class
  private
    FCalculadora: TCalculadoraManutencaoService;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    [TestCase('PlacaAntigaComTraco', 'ABC-1234,ABC1234,False')]
    [TestCase('PlacaAntigaSemTraco', 'xyz9876,XYZ9876,False')]
    [TestCase('PlacaMercosul', 'BRA2E19,BRA2E19,True')]
    procedure DeveValidarEFormatarPlacasCorretamente(const AEntrada, AEsperado: string; AEsperadoMercosul: Boolean);

    [Test]
    [TestCase('CurtaDemais', 'ABC123')]
    [TestCase('NumerosNoInicio', '123ABCD')]
    [TestCase('CaracterEspecial', 'AB@1234')]
    procedure DeveRejeitarPlacasInvalidas(const APlacaInvalida: string);

    [Test]
    procedure DeveRejeitarQuilometragemNegativa;

    [Test]
    procedure NaoDevePermitirOdometroRetroativo;

    [Test]
    procedure DeveCalcularManutencaoEmDiaProximaEVencida;
  end;

implementation

procedure TFleetCareDomainTests.Setup;
begin
  FCalculadora := TCalculadoraManutencaoService.Create(1000, 15);
end;

procedure TFleetCareDomainTests.TearDown;
begin
  FCalculadora.Free;
end;

procedure TFleetCareDomainTests.DeveValidarEFormatarPlacasCorretamente(
  const AEntrada, AEsperado: string; AEsperadoMercosul: Boolean);
var
  LPlaca: TPlaca;
begin
  LPlaca := TPlaca.Criar(AEntrada);
  Assert.AreEqual(AEsperado, LPlaca.Valor);
  Assert.AreEqual(AEsperadoMercosul, LPlaca.EhMercosul);
end;

procedure TFleetCareDomainTests.DeveRejeitarPlacasInvalidas(const APlacaInvalida: string);
begin
  Assert.WillRaise(
    procedure
    begin
      TPlaca.Criar(APlacaInvalida);
    end,
    EDomainValidationException);
end;

procedure TFleetCareDomainTests.DeveRejeitarQuilometragemNegativa;
begin
  Assert.WillRaise(
    procedure
    begin
      TQuilometragem.Criar(-10);
    end,
    EDomainValidationException);
end;

procedure TFleetCareDomainTests.NaoDevePermitirOdometroRetroativo;
var
  LVeiculo: TVeiculo;
begin
  LVeiculo := TVeiculo.Create(
    TPlaca.Criar('BRA2E19'), 'Fiat', 'Strada', 2024, TQuilometragem.Criar(25000));
  try
    Assert.WillRaise(
      procedure
      begin
        LVeiculo.RegistrarNovaLeituraOdometro(TQuilometragem.Criar(24999), Now);
      end,
      EDomainValidationException);
  finally
    LVeiculo.Free;
  end;
end;

procedure TFleetCareDomainTests.DeveCalcularManutencaoEmDiaProximaEVencida;
var
  LPlano: TPlanoManutencao;
  LDataBase: TDateTime;
  LDiag: TDiagnosticoPlano;
begin
  LDataBase := EncodeDate(2026, 1, 1);
  LPlano := TPlanoManutencao.Create(
    1, 'Troca de Óleo', 10000, 180, TQuilometragem.Criar(10000), LDataBase);
  try
    LDiag := FCalculadora.AvaliarPlano(LPlano, 15000, IncDay(LDataBase, 60));
    Assert.AreEqual(smEmDia, LDiag.Status);
    Assert.AreEqual(5000, LDiag.KmRestantes);

    LDiag := FCalculadora.AvaliarPlano(LPlano, 19500, IncDay(LDataBase, 60));
    Assert.AreEqual(smProxima, LDiag.Status);

    LDiag := FCalculadora.AvaliarPlano(LPlano, 12000, IncDay(LDataBase, 190));
    Assert.AreEqual(smVencida, LDiag.Status);
  finally
    LPlano.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TFleetCareDomainTests);

end.