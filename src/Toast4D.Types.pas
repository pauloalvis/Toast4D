unit Toast4D.Types;

{
  Toast4D — Types Unit
  Tipos, enums, records e constantes globais da biblioteca.
  Compatível com Delphi 11 Alexandria e superior (VCL).
}

interface

type
  /// <summary>
  /// Tipo visual do toast, determina cor e ícone.
  /// </summary>
  TToastType = (
    ttSuccess,   // Verde — operação bem-sucedida
    ttError,     // Vermelho — erro / falha
    ttWarning,   // Amarelo — atenção
    ttInfo       // Azul — informação
  );

  /// <summary>
  /// Posição na tela onde os toasts serão exibidos.
  /// </summary>
  TToastPosition = (
    tpTopRight,
    tpTopLeft,
    tpBottomRight,
    tpBottomLeft,
    tpTopCenter,
    tpBottomCenter
  );

  /// <summary>
  /// Opções de configuração de um toast individual.
  /// Use TToastOptions.Default para obter os valores padrão.
  /// </summary>
  TToastOptions = record
    Title         : string;
    Message       : string;
    ToastType     : TToastType;
    Position      : TToastPosition;
    Duration      : Integer;   // Duração em ms (0 = não fecha automaticamente)
    ShowProgressBar  : Boolean;
    ShowCloseButton  : Boolean;
    ClickToDismiss   : Boolean;
    MaxWidth      : Integer;  // Largura do toast em pixels

    class function Default: TToastOptions; static;
  end;

const
  // --- Layout
  TOAST_WIDTH         = 360;
  TOAST_MIN_HEIGHT    = 86;
  TOAST_MARGIN        = 14;    // Margem entre toasts e da borda da tela
  TOAST_ACCENT_WIDTH  = 5;     // (reservado)
  TOAST_PADDING_H     = 16;    // Padding horizontal interno
  TOAST_PADDING_V     = 12;    // Padding vertical interno
  TOAST_ICON_SIZE     = 34;    // Tamanho da área do ícone
  TOAST_RADIUS        = 8;     // Raio dos cantos arredondados

  // --- Animação
  TOAST_ANIM_STEPS    = 20;    // Passos da animação de entrada/saída
  TOAST_ANIM_INTERVAL = 12;    // Ms por passo (~60fps)
  TOAST_FADE_ALPHA    = 245;   // Alpha máximo (quase opaco)

  // --- Tipografia
  TOAST_FONT_TITLE    = 11;    // pt — título
  TOAST_FONT_MESSAGE  = 10;    // pt — mensagem

  // --- Tempo padrão
  TOAST_DEFAULT_DURATION = 4000; // ms

implementation

{ TToastOptions }

class function TToastOptions.Default: TToastOptions;
begin
  Result.Title           := '';
  Result.Message         := '';
  Result.ToastType       := ttInfo;
  Result.Position        := tpTopRight;
  Result.Duration        := TOAST_DEFAULT_DURATION;
  Result.ShowProgressBar := True;
  Result.ShowCloseButton := True;
  Result.ClickToDismiss  := True;
  Result.MaxWidth        := TOAST_WIDTH;
end;

end.
