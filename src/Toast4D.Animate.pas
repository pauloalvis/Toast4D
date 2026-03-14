unit Toast4D.Animate;

{
  Toast4D — Animate Unit
  Engine de animação para entrada (slide-in + fade-in) e
  saída (slide-out + fade-out) dos toasts.
  Compatível com Delphi 11 Alexandria e superior (VCL).
}

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.ExtCtrls,
  Vcl.Forms,
  Toast4D.Types;

type
  TAnimationType = (atSlideIn, atSlideOut);

  TAnimationCompleteEvent = procedure(Sender: TObject) of object;

  /// <summary>
  /// Gerencia a animação de slide + fade de um único TForm.
  /// Cria internamente um TTimer e ao final dispara OnComplete.
  /// </summary>
  TToastAnimator = class(TObject)
  private
    FTimer         : TTimer;
    FForm          : TForm;
    FAnimType      : TAnimationType;
    FStep          : Integer;
    FTargetLeft    : Integer;
    FTargetTop     : Integer;
    FOnComplete    : TAnimationCompleteEvent;

    procedure OnTimer(Sender: TObject);
    function  EaseOutCubic(T: Double): Double;
  public
    constructor Create(AForm: TForm; AType: TAnimationType;
                       ATargetLeft, ATargetTop: Integer); reintroduce;
    destructor  Destroy; override;

    procedure Start;
    procedure Stop;

    property OnComplete: TAnimationCompleteEvent read FOnComplete write FOnComplete;
  end;

implementation

uses
  Winapi.Windows,
  System.Math;

{ TToastAnimator }

constructor TToastAnimator.Create(AForm: TForm; AType: TAnimationType;
                                   ATargetLeft, ATargetTop: Integer);
begin
  inherited Create;
  FForm       := AForm;
  FAnimType   := AType;
  FTargetLeft := ATargetLeft;
  FTargetTop  := ATargetTop;
  FStep       := 0;

  FTimer          := TTimer.Create(nil);
  FTimer.Enabled  := False;
  FTimer.Interval := TOAST_ANIM_INTERVAL;
  FTimer.OnTimer  := OnTimer;
end;

destructor TToastAnimator.Destroy;
begin
  FTimer.Free;
  inherited;
end;

procedure TToastAnimator.Start;
begin
  FStep := 0;

  if FAnimType = atSlideIn then
  begin
    // 1. Garante que o HWND existe ANTES de posicionar
    if not FForm.HandleAllocated then
      FForm.HandleNeeded;

    // 2. Posiciona SEM mostrar (SWP_NOACTIVATE + SWP_NOZORDER evitam foco)
    SetWindowPos(FForm.Handle, HWND_TOPMOST,
                 FTargetLeft, FTargetTop, 0, 0,
                 SWP_NOSIZE or SWP_NOACTIVATE or SWP_NOSENDCHANGING);

    // 3. Garante transparência total antes de exibir
    FForm.AlphaBlend      := True;
    FForm.AlphaBlendValue := 0;

    // 4. Exibe sem ativar (sem piscar, sem foco, na posição correta)
    ShowWindow(FForm.Handle, SW_SHOWNOACTIVATE);
    FForm.Visible := True; // Sincroniza estado do VCL
  end;

  FTimer.Enabled := True;
end;

procedure TToastAnimator.Stop;
begin
  FTimer.Enabled := False;
end;

function TToastAnimator.EaseOutCubic(T: Double): Double;
begin
  Result := 1 - Power(1 - T, 3);
end;

procedure TToastAnimator.OnTimer(Sender: TObject);
var
  Progress : Double;
  Alpha    : Byte;
begin
  Inc(FStep);

  if FStep >= TOAST_ANIM_STEPS then
  begin
    FTimer.Enabled := False;

    if FAnimType = atSlideIn then
      FForm.AlphaBlendValue := TOAST_FADE_ALPHA
    else
      FForm.AlphaBlendValue := 0;

    if Assigned(FOnComplete) then
      FOnComplete(Self);
    Exit;
  end;

  Progress := EaseOutCubic(FStep / TOAST_ANIM_STEPS);

  if FAnimType = atSlideIn then
    // Fade-in: 0 → TOAST_FADE_ALPHA
    Alpha := Round(TOAST_FADE_ALPHA * Progress)
  else
    // Fade-out: TOAST_FADE_ALPHA → 0
    Alpha := Round(TOAST_FADE_ALPHA * (1 - Progress));

  FForm.AlphaBlendValue := Alpha;
end;

end.
