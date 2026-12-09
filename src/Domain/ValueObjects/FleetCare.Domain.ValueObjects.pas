unit FleetCare.Domain.ValueObjects;

interface

uses
  System.SysUtils;

type
  EDomainValidationException = class(Exception);

  TPlaca = record
  private
    FValor: string;
    class function Normalizar(const APlaca: string): string; static;
  public
    class function Criar(const AValor: string): TPlaca; static;
    class function Valida(const AValor: string): Boolean; static;
    function Mercosul: Boolean;
    function Formatada: string;
    property Valor: string read FValor;

    class operator Equal(const A, B: TPlaca): Boolean;
    class operator NotEqual(const A, B: TPlaca): Boolean;
  end;

  TQuilometragem = record
  private
    FValorKm: Integer;
  public
    class function Criar(AValorKm: Integer): TQuilometragem; static;
    function DiferencaPara(const AOutra: TQuilometragem): Integer;
    property ValorKm: Integer read FValorKm;

    class operator Equal(const A, B: TQuilometragem): Boolean;
    class operator LessThan(const A, B: TQuilometragem): Boolean;
    class operator GreaterThan(const A, B: TQuilometragem): Boolean;
    class operator GreaterThanOrEqual(const A, B: TQuilometragem): Boolean;
  end;

implementation

{ TPlaca }

class function TPlaca.Normalizar(const APlaca: string): string;
begin
  Result := UpperCase(Trim(APlaca));
  Result := StringReplace(Result, '-', '', [rfReplaceAll]);
  Result := StringReplace(Result, ' ', '', [rfReplaceAll]);
end;

class function TPlaca.Valida(const AValor: string): Boolean;
var
  LNormalizada: string;
begin
  LNormalizada := Normalizar(AValor);

  Result := (Length(LNormalizada) = 7) and
    CharInSet(LNormalizada[1], ['A'..'Z']) and
    CharInSet(LNormalizada[2], ['A'..'Z']) and
    CharInSet(LNormalizada[3], ['A'..'Z']) and
    CharInSet(LNormalizada[4], ['0'..'9']) and
    CharInSet(LNormalizada[5], ['0'..'9', 'A'..'Z']) and
    CharInSet(LNormalizada[6], ['0'..'9']) and
    CharInSet(LNormalizada[7], ['0'..'9']);
end;

class function TPlaca.Criar(const AValor: string): TPlaca;
var
  LNormalizada: string;
begin
  LNormalizada := Normalizar(AValor);

  if not Valida(LNormalizada) then
    raise EDomainValidationException.CreateFmt(
      'Placa inválida: "%s". Use o padrão antigo (ABC-1234) ou Mercosul (ABC1D23).',
      [AValor]
    );

  Result.FValor := LNormalizada;
end;

function TPlaca.Mercosul: Boolean;
begin
  Result := (Length(FValor) = 7) and CharInSet(FValor[5], ['A'..'Z']);
end;

function TPlaca.Formatada: string;
begin
  if Length(FValor) = 7 then
    Result := Copy(FValor, 1, 3) + '-' + Copy(FValor, 4, 4)
  else
    Result := FValor;
end;

class operator TPlaca.Equal(const A, B: TPlaca): Boolean;
begin
  Result := SameText(A.FValor, B.FValor);
end;

class operator TPlaca.NotEqual(const A, B: TPlaca): Boolean;
begin
  Result := not (A = B);
end;

{ TQuilometragem }

class function TQuilometragem.Criar(AValorKm: Integer): TQuilometragem;
begin
  if AValorKm < 0 then
    raise EDomainValidationException.Create('A quilometragem não pode ser negativa.');

  Result.FValorKm := AValorKm;
end;

function TQuilometragem.DiferencaPara(const AOutra: TQuilometragem): Integer;
begin
  Result := Abs(FValorKm - AOutra.FValorKm);
end;

class operator TQuilometragem.Equal(const A, B: TQuilometragem): Boolean;
begin
  Result := A.FValorKm = B.FValorKm;
end;

class operator TQuilometragem.LessThan(const A, B: TQuilometragem): Boolean;
begin
  Result := A.FValorKm < B.FValorKm;
end;

class operator TQuilometragem.GreaterThan(const A, B: TQuilometragem): Boolean;
begin
  Result := A.FValorKm > B.FValorKm;
end;

class operator TQuilometragem.GreaterThanOrEqual(const A, B: TQuilometragem): Boolean;
begin
  Result := A.FValorKm >= B.FValorKm;
end;

end.