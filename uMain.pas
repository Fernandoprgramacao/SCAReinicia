unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Dialogs, Vcl.Forms, Winapi.ShellAPI, System.IniFiles;

type
  TfrmMain = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    procedure CriarTarefaAgendada;
    procedure SalvarConfigIni;
    procedure FinalizarProcessosSCA;
    procedure IniciarProcessosSCA;
    function GetCaminhoSistema: string;
  public
    { Public declarations }
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

function TfrmMain.GetCaminhoSistema: string;
begin
  // Retorna o caminho fixo do sistema
  Result := 'D:\PROSISTEMAS\SCA\';
end;

procedure TfrmMain.FinalizarProcessosSCA;
var
  Cmd: string;
begin
  // Mata todos os processos SCA
  Cmd := 'taskkill /f /im sca*.exe >nul 2>&1';
  ShellExecute(0, 'open', 'cmd.exe', PChar('/c ' + Cmd), nil, SW_HIDE);
  Sleep(2000);
end;

procedure TfrmMain.IniciarProcessosSCA;
var
  Caminho: string;
begin
  Caminho := GetCaminhoSistema;

  // Inicia os principais processos do SCA (você pode adicionar mais)
  if FileExists(Caminho + 'scaBiometria.exe') then
    ShellExecute(0, 'open', PChar(Caminho + 'scaBiometria.exe'), nil, nil, SW_HIDE);

  if FileExists(Caminho + 'scaCatracaMonitor.exe') then
    ShellExecute(0, 'open', PChar(Caminho + 'scaCatracaMonitor.exe'), nil, nil, SW_HIDE);

  if FileExists(Caminho + 'scaControliD.exe') then
    ShellExecute(0, 'open', PChar(Caminho + 'scaControliD.exe'), nil, nil, SW_HIDE);

  if FileExists(Caminho + 'scaTopdata.exe') then
    ShellExecute(0, 'open', PChar(Caminho + 'scaTopdata.exe'), nil, nil, SW_HIDE);

  if FileExists(Caminho + 'scaHenry.exe') then
    ShellExecute(0, 'open', PChar(Caminho + 'scaHenry.exe'), nil, nil, SW_HIDE);
end;

procedure TfrmMain.SalvarConfigIni;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'programas.ini');
  try
    Ini.WriteString('Config', 'CaminhoSistema', 'D:\PROSISTEMAS\SCA\');
    Ini.WriteInteger('Config', 'Exe', 1);
  finally
    Ini.Free;
  end;
end;

procedure TfrmMain.CriarTarefaAgendada;
var
  Comando: string;
  NomeTarefa: string;
  CaminhoExe: string;
begin
  NomeTarefa := 'SCA Reinicia';
  CaminhoExe := 'D:\PROSISTEMAS\SCA\SCAReinicia.exe';

  // Lista de horários
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 06" /tr "' + CaminhoExe + '" /sc daily /st 06:00 /f' + #13#10;
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 08" /tr "' + CaminhoExe + '" /sc daily /st 08:00 /f' + #13#10;
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 10" /tr "' + CaminhoExe + '" /sc daily /st 10:00 /f' + #13#10;
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 12" /tr "' + CaminhoExe + '" /sc daily /st 12:00 /f' + #13#10;
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 14" /tr "' + CaminhoExe + '" /sc daily /st 14:00 /f' + #13#10;
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 16" /tr "' + CaminhoExe + '" /sc daily /st 16:00 /f' + #13#10;
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 18" /tr "' + CaminhoExe + '" /sc daily /st 18:00 /f' + #13#10;
  Comando := Comando + '/create /tn "' + NomeTarefa + ' 20" /tr "' + CaminhoExe + '" /sc daily /st 20:00 /f';

  // Salva em um arquivo .bat temporário
  with TStringList.Create do
  try
    Text := Comando;
    SaveToFile(ExtractFilePath(ParamStr(0)) + 'criar_tarefas.bat');
  finally
    Free;
  end;

  // Executa o arquivo .bat como administrador
  ShellExecute(0, 'runas', 'cmd.exe',
    PChar('/c ' + ExtractFilePath(ParamStr(0)) + 'criar_tarefas.bat'),
    nil, SW_HIDE);

  Sleep(3000);
  DeleteFile(ExtractFilePath(ParamStr(0)) + 'criar_tarefas.bat');
end;

procedure TfrmMain.FormCreate(Sender: TObject);
var
  Resposta: Integer;
begin
  // Esconde o formulário
  Application.ShowMainForm := False;
  Visible := False;
  Hide;

  // Verifica se o arquivo INI já existe (primeira execução)
  if not FileExists(ExtractFilePath(ParamStr(0)) + 'programas.ini') then
  begin
    // Primeira execução - pergunta se quer criar a tarefa
    Resposta := MessageBox(0,
      'Deseja criar as tarefas agendadas para reiniciar os processos do SCA?' + #13#10 +
      'Horários: 06:00, 08:00, 10:00, 12:00, 14:00, 16:00, 18:00, 20:00' + #13#10#13#10 +
      'IMPORTANTE: Execute este programa como ADMINISTRADOR!',
      'Configurador SCA',
      MB_YESNO + MB_ICONQUESTION + MB_DEFBUTTON1);

    if Resposta = IDYES then
    begin
      CriarTarefaAgendada;
      SalvarConfigIni;
      MessageBox(0,
        'Tarefas agendadas criadas com sucesso!' + #13#10 +
        'Verifique no Agendador de Tarefas do Windows.',
        'Configurador SCA',
        MB_OK + MB_ICONINFORMATION);
    end;
  end
  else
  begin
    // Já configurado - apenas reinicia os processos
    FinalizarProcessosSCA;
    IniciarProcessosSCA;
  end;

  // Finaliza o aplicativo
  Application.Terminate;
end;

end.
