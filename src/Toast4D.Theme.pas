unit Toast4D.Theme;

{
  Toast4D — Theme Unit
  Paleta de cores, ícones e estilo visual por tipo de toast.
  Compatível com Delphi 11 Alexandria e superior (VCL).
}

interface

uses
  System.SysUtils,
  Winapi.Windows,
  Vcl.Graphics,
  Toast4D.Types;

type
  /// <summary>
  /// Tema visual completo de um tipo de toast.
  /// </summary>
  TToastTheme = record
    Background   : TColor;   // Cor de fundo do toast
    AccentColor  : TColor;   // Cor da barra lateral e da progress bar
    TitleColor   : TColor;   // Cor do título
    MessageColor : TColor;   // Cor da mensagem
    CloseColor   : TColor;   // Cor do botão fechar
    IconGlyph    : string;   // Caractere Unicode do ícone
    IconColor    : TColor;   // Cor do ícone
  end;

/// <summary>
/// Retorna o tema visual para o tipo de toast informado.
/// </summary>
function GetToastTheme(const AType: TToastType): TToastTheme;

/// <summary>
/// Converte uma string hexadecimal (#RRGGBB) para TColor (BGR do Windows).
/// </summary>
function HexToColor(const AHex: string): TColor;

implementation

function HexToColor(const AHex: string): TColor;
var
  S: string;
  R, G, B: Byte;
begin
  S := AHex;
  if (Length(S) > 0) and (S[1] = '#') then
    Delete(S, 1, 1);
  R := StrToInt('$' + Copy(S, 1, 2));
  G := StrToInt('$' + Copy(S, 3, 2));
  B := StrToInt('$' + Copy(S, 5, 2));
  Result := RGB(R, G, B);
end;

function GetToastTheme(const AType: TToastType): TToastTheme;
const
  WHITE     = '#FFFFFF';
  WHITE_SUB = '#E8E8E8';  // Branco levemente acinzentado para mensagem
  CLOSE_CLR = '#CCCCCC';  // Cinza claro para o ×
begin
  Result.AccentColor := 0; // não utilizado

  // Texto branco em todos os tipos
  Result.TitleColor   := HexToColor(WHITE);
  Result.MessageColor := HexToColor(WHITE_SUB);
  Result.CloseColor   := HexToColor(CLOSE_CLR);

  case AType of
    ttSuccess:
    begin
      // Bootstrap success escurecido: bom contraste com branco
      Result.Background := HexToColor('#157347');
      Result.IconGlyph  := #$2713;  // ✓
      Result.IconColor  := HexToColor(WHITE);
    end;
    ttError:
    begin
      // Bootstrap danger escurecido
      Result.Background := HexToColor('#B02A37');
      Result.IconGlyph  := #$2715;  // ✕
      Result.IconColor  := HexToColor(WHITE);
    end;
    ttWarning:
    begin
      // Âmbar escuro — legível com branco
      Result.Background := HexToColor('#CC8800');
      Result.IconGlyph  := #$26A0;  // ⚠
      Result.IconColor  := HexToColor(WHITE);
    end;
    ttInfo:
    begin
      // Ciano escuro — legível com branco
      Result.Background := HexToColor('#087990');
      Result.IconGlyph  := #$2139;  // ℹ
      Result.IconColor  := HexToColor(WHITE);
    end;
  end;
end;

end.
