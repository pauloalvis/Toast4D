unit Toast4D.Manager;

{
  Toast4D — Manager Unit
  TToastManager: singleton responsável por criar, posicionar,
  empilhar e gerenciar o ciclo de vida de todos os toasts ativos.
  Compatível com Delphi 11 Alexandria e superior (VCL).
}

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  Winapi.Windows,
  Vcl.Forms,
  Toast4D.Types,
  Toast4D.Form;

type
  /// <summary>
  /// Singleton que gerencia todos os toasts ativos na tela.
  /// Não instancie diretamente — use TToastManager.Instance.
  /// </summary>
  TToastManager = class(TObject)
  private
    class var FInstance : TToastManager;

    // Campos de instância (o 'var' encerra o bloco class var)
    var
    FToasts          : TDictionary<TToastPosition, TList<TToastForm>>;
    FDefaultPosition : TToastPosition;
    FDefaultDuration : Integer;
    FShowProgressBar : Boolean;
    FShowCloseButton : Boolean;
    FClickToDismiss  : Boolean;
    FMaxToastsPerPos : Integer;

    constructor CreateManager;
    procedure OnToastDismiss(Sender: TObject);
    function  CalcLeft(APosition: TToastPosition; AWidth: Integer): Integer;
    function  CalcTop(APosition: TToastPosition; AIndex: Integer; AHeight: Integer): Integer;
    procedure ReorganizeStack(APosition: TToastPosition);

  public
    destructor Destroy; override;
    class function Instance: TToastManager;
    class procedure ReleaseInstance;

    /// <summary>Exibe um toast com as opções fornecidas.</summary>
    procedure Show(const AOptions: TToastOptions);

    /// <summary>Remove todos os toasts visíveis.</summary>
    procedure DismissAll;

    // Configurações globais (afetam novos toasts criados sem opções explícitas)
    property DefaultPosition : TToastPosition read FDefaultPosition write FDefaultPosition;
    property DefaultDuration : Integer        read FDefaultDuration write FDefaultDuration;
    property ShowProgressBar : Boolean        read FShowProgressBar write FShowProgressBar;
    property ShowCloseButton : Boolean        read FShowCloseButton write FShowCloseButton;
    property ClickToDismiss  : Boolean        read FClickToDismiss  write FClickToDismiss;
    property MaxToastsPerPos : Integer        read FMaxToastsPerPos write FMaxToastsPerPos;
  end;

implementation

{ TToastManager }

constructor TToastManager.CreateManager;
var
  Pos : TToastPosition;
begin
  inherited Create;
  FToasts          := TDictionary<TToastPosition, TList<TToastForm>>.Create;
  FDefaultPosition := tpTopRight;
  FDefaultDuration := TOAST_DEFAULT_DURATION;
  FShowProgressBar := True;
  FShowCloseButton := True;
  FClickToDismiss  := True;
  FMaxToastsPerPos := 5;

  for Pos := Low(TToastPosition) to High(TToastPosition) do
    FToasts.Add(Pos, TList<TToastForm>.Create);
end;

destructor TToastManager.Destroy;
var
  Pos   : TToastPosition;
  Toast : TToastForm;
  List  : TList<TToastForm>;
begin
  for Pos := Low(TToastPosition) to High(TToastPosition) do
    if FToasts.TryGetValue(Pos, List) then
    begin
      for Toast in List do
        Toast.Free;
      List.Free;
    end;
  FToasts.Free;
  inherited;
end;

class function TToastManager.Instance: TToastManager;
begin
  if not Assigned(FInstance) then
    FInstance := TToastManager.CreateManager;
  Result := FInstance;
end;

class procedure TToastManager.ReleaseInstance;
begin
  FreeAndNil(FInstance);
end;

// ── Cálculo de posição ───────────────────────────────────────────────────────

function TToastManager.CalcLeft(APosition: TToastPosition; AWidth: Integer): Integer;
var
  ScreenW : Integer;
begin
  ScreenW := Screen.Width;
  case APosition of
    tpTopRight, tpBottomRight:
      Result := ScreenW - AWidth - TOAST_MARGIN;
    tpTopLeft, tpBottomLeft:
      Result := TOAST_MARGIN;
    tpTopCenter, tpBottomCenter:
      Result := (ScreenW - AWidth) div 2;
  else
    Result := ScreenW - AWidth - TOAST_MARGIN;
  end;
end;

function TToastManager.CalcTop(APosition: TToastPosition; AIndex: Integer; AHeight: Integer): Integer;
var
  ScreenH    : Integer;
  Offset     : Integer;
  IsBottom   : Boolean;
begin
  ScreenH  := Screen.Height;
  Offset   := AIndex * (AHeight + TOAST_MARGIN);
  IsBottom := APosition in [tpBottomRight, tpBottomLeft, tpBottomCenter];

  if IsBottom then
    Result := ScreenH - TOAST_MARGIN - AHeight - Offset
  else
    Result := TOAST_MARGIN + Offset;
end;

// ── Show ─────────────────────────────────────────────────────────────────────

procedure TToastManager.Show(const AOptions: TToastOptions);
var
  Toast  : TToastForm;
  List   : TList<TToastForm>;
  PosX   : Integer;
  PosY   : Integer;
  Idx    : Integer;
begin
  List := FToasts[AOptions.Position];

  // Remove o mais antigo se atingiu o limite
  if List.Count >= FMaxToastsPerPos then
    if List.Count > 0 then
      List[0].Dismiss;

  Toast := TToastForm.CreateToast(Application, AOptions);
  Toast.OnDismiss := OnToastDismiss;

  Idx  := List.Count;
  PosX := CalcLeft(AOptions.Position, Toast.Width);
  PosY := CalcTop(AOptions.Position, Idx, Toast.Height);

  List.Add(Toast);
  Toast.ShowAt(PosX, PosY);
end;

// ── Dismiss ──────────────────────────────────────────────────────────────────

procedure TToastManager.OnToastDismiss(Sender: TObject);
var
  Toast : TToastForm;
  List  : TList<TToastForm>;
  Pos   : TToastPosition;
begin
  Toast := Sender as TToastForm;
  Pos   := Toast.Options.Position;

  if FToasts.TryGetValue(Pos, List) then
    List.Remove(Toast);

  // Libera o form com segurança (após o dispatcher de mensagens)
  Toast.Release;

  // Reorganiza os toasts restantes
  ReorganizeStack(Pos);
end;

procedure TToastManager.ReorganizeStack(APosition: TToastPosition);
var
  List  : TList<TToastForm>;
  I     : Integer;
  Toast : TToastForm;
  PosX  : Integer;
  PosY  : Integer;
begin
  if not FToasts.TryGetValue(APosition, List) then Exit;

  for I := 0 to List.Count - 1 do
  begin
    Toast := List[I];
    PosX  := CalcLeft(APosition, Toast.Width);
    PosY  := CalcTop(APosition, I, Toast.Height);
    // Anima suavemente para o novo slot
    Toast.SetBounds(PosX, PosY, Toast.Width, Toast.Height);
  end;
end;

procedure TToastManager.DismissAll;
var
  Pos   : TToastPosition;
  List  : TList<TToastForm>;
  Snap  : TArray<TToastForm>;
  I     : Integer;
begin
  for Pos := Low(TToastPosition) to High(TToastPosition) do
    if FToasts.TryGetValue(Pos, List) then
    begin
      // Snapshot para evitar modificação durante iteração
      Snap := List.ToArray;
      for I := 0 to High(Snap) do
        Snap[I].Dismiss;
    end;
end;

end.
