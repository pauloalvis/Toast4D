unit Toast4D;

{
  Toast4D — Facade Unit (Entry Point)
  Interface pública simplificada para uso da biblioteca.

  Uso básico:
    uses Toast4D;

    Toast.Success('Salvo!', 'Registro gravado com sucesso.');
    Toast.Error('Falha!', 'Erro ao conectar ao servidor.');
    Toast.Warning('Atenção', 'Sessão expirando em 1 minuto.');
    Toast.Info('Dica', 'Pressione F5 para atualizar.');

  Uso avançado com opções:
    var Opts := TToastOptions.Default;
    Opts.Position        := tpBottomRight;
    Opts.Duration        := 6000;
    Opts.ShowProgressBar := True;
    Toast.Show(Opts);

  Configuração global:
    Toast.DefaultPosition := tpTopRight;
    Toast.DefaultDuration := 4000;

  Compatível com Delphi 11 Alexandria e superior (VCL).
}

interface

uses
  Toast4D.Types,
  Toast4D.Manager;

type
  /// <summary>
  /// Facade estática para a biblioteca Toast4D.
  /// Todos os métodos são class procedures — não é necessário instanciar.
  /// </summary>
  TToast = class
  private
    class function GetManager: TToastManager; inline;
    class function BuildOptions(const ATitle, AMessage: string;
                                AType: TToastType): TToastOptions;
  public
    // ── Atalhos rápidos ─────────────────────────────────────────────────────

    /// <summary>Exibe um toast de sucesso (verde).</summary>
    class procedure Success(const ATitle: string; const AMessage: string = ''); overload;
    /// <summary>Exibe um toast de erro (vermelho).</summary>
    class procedure Error  (const ATitle: string; const AMessage: string = ''); overload;
    /// <summary>Exibe um toast de aviso (amarelo).</summary>
    class procedure Warning(const ATitle: string; const AMessage: string = ''); overload;
    /// <summary>Exibe um toast informativo (azul).</summary>
    class procedure Info   (const ATitle: string; const AMessage: string = ''); overload;

    // ── Controle total ───────────────────────────────────────────────────────

    /// <summary>Exibe um toast com opções completas.</summary>
    class procedure Show(const AOptions: TToastOptions); overload;

    /// <summary>Fecha todos os toasts visíveis.</summary>
    class procedure DismissAll;

    // ── Configuração global ──────────────────────────────────────────────────

    class function  GetDefaultPosition: TToastPosition; static;
    class procedure SetDefaultPosition(AValue: TToastPosition); static;

    class function  GetDefaultDuration: Integer; static;
    class procedure SetDefaultDuration(AValue: Integer); static;

    class function  GetShowProgressBar: Boolean; static;
    class procedure SetShowProgressBar(AValue: Boolean); static;

    class function  GetShowCloseButton: Boolean; static;
    class procedure SetShowCloseButton(AValue: Boolean); static;

    class function  GetClickToDismiss: Boolean; static;
    class procedure SetClickToDismiss(AValue: Boolean); static;

    class function  GetMaxToastsPerPosition: Integer; static;
    class procedure SetMaxToastsPerPosition(AValue: Integer); static;

    class property DefaultPosition     : TToastPosition read GetDefaultPosition     write SetDefaultPosition;
    class property DefaultDuration     : Integer        read GetDefaultDuration     write SetDefaultDuration;
    class property ShowProgressBar     : Boolean        read GetShowProgressBar     write SetShowProgressBar;
    class property ShowCloseButton     : Boolean        read GetShowCloseButton     write SetShowCloseButton;
    class property ClickToDismiss      : Boolean        read GetClickToDismiss      write SetClickToDismiss;
    class property MaxToastsPerPosition: Integer        read GetMaxToastsPerPosition write SetMaxToastsPerPosition;
  end;

/// <summary>
/// Atalho global para TToast.
/// Permite: Toast.Success('Olá', 'Mensagem'); (sem qualificador de classe)
/// </summary>
function Toast: TToast;

implementation

// ── Atalho global ─────────────────────────────────────────────────────────────

function Toast: TToast;
begin
  Result := nil; // TToast usa apenas class methods — sem instância necessária
end;

{ TToast }

class function TToast.GetManager: TToastManager;
begin
  Result := TToastManager.Instance;
end;

class function TToast.BuildOptions(const ATitle, AMessage: string;
                                    AType: TToastType): TToastOptions;
begin
  Result               := TToastOptions.Default;
  Result.Title         := ATitle;
  Result.Message       := AMessage;
  Result.ToastType     := AType;
  Result.Position      := GetManager.DefaultPosition;
  Result.Duration      := GetManager.DefaultDuration;
  Result.ShowProgressBar := GetManager.ShowProgressBar;
  Result.ShowCloseButton := GetManager.ShowCloseButton;
  Result.ClickToDismiss  := GetManager.ClickToDismiss;
end;

// ── Atalhos ───────────────────────────────────────────────────────────────────

class procedure TToast.Success(const ATitle: string; const AMessage: string);
begin
  GetManager.Show(BuildOptions(ATitle, AMessage, ttSuccess));
end;

class procedure TToast.Error(const ATitle: string; const AMessage: string);
begin
  GetManager.Show(BuildOptions(ATitle, AMessage, ttError));
end;

class procedure TToast.Warning(const ATitle: string; const AMessage: string);
begin
  GetManager.Show(BuildOptions(ATitle, AMessage, ttWarning));
end;

class procedure TToast.Info(const ATitle: string; const AMessage: string);
begin
  GetManager.Show(BuildOptions(ATitle, AMessage, ttInfo));
end;

class procedure TToast.Show(const AOptions: TToastOptions);
begin
  GetManager.Show(AOptions);
end;

class procedure TToast.DismissAll;
begin
  GetManager.DismissAll;
end;

// ── Propriedades globais ──────────────────────────────────────────────────────

class function TToast.GetDefaultPosition: TToastPosition;
begin Result := TToastManager.Instance.DefaultPosition; end;

class procedure TToast.SetDefaultPosition(AValue: TToastPosition);
begin TToastManager.Instance.DefaultPosition := AValue; end;

class function TToast.GetDefaultDuration: Integer;
begin Result := TToastManager.Instance.DefaultDuration; end;

class procedure TToast.SetDefaultDuration(AValue: Integer);
begin TToastManager.Instance.DefaultDuration := AValue; end;

class function TToast.GetShowProgressBar: Boolean;
begin Result := TToastManager.Instance.ShowProgressBar; end;

class procedure TToast.SetShowProgressBar(AValue: Boolean);
begin TToastManager.Instance.ShowProgressBar := AValue; end;

class function TToast.GetShowCloseButton: Boolean;
begin Result := TToastManager.Instance.ShowCloseButton; end;

class procedure TToast.SetShowCloseButton(AValue: Boolean);
begin TToastManager.Instance.ShowCloseButton := AValue; end;

class function TToast.GetClickToDismiss: Boolean;
begin Result := TToastManager.Instance.ClickToDismiss; end;

class procedure TToast.SetClickToDismiss(AValue: Boolean);
begin TToastManager.Instance.ClickToDismiss := AValue; end;

class function TToast.GetMaxToastsPerPosition: Integer;
begin Result := TToastManager.Instance.MaxToastsPerPos; end;

class procedure TToast.SetMaxToastsPerPosition(AValue: Integer);
begin TToastManager.Instance.MaxToastsPerPos := AValue; end;

initialization
  // O Manager é criado sob demanda na primeira chamada.
finalization
  TToastManager.ReleaseInstance;

end.
