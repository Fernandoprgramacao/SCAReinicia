unit uCore;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes;

procedure FinalizarProcesso(const NomeExe: string);
procedure IniciarPrograma(const CaminhoExeCompleto: string);

implementation

procedure ExecutarCmdOculto(const Cmd: string);
var
  SI: TStartupInfo;
  PI: TProcessInformation;
begin
  ZeroMemory(@SI, SizeOf(SI));
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE;

  if CreateProcess(nil, PChar('cmd.exe /c ' + Cmd), nil, nil, False,
                CREATE_NO_WINDOW, nil, nil, SI, PI) then
  begin
    WaitForSingleObject(PI.hProcess, 5000);
    CloseHandle(PI.hProcess);
    CloseHandle(PI.hThread);
  end;
end;

procedure FinalizarProcesso(const NomeExe: string);
var
  Cmd: string;
begin
  if Trim(NomeExe) = '' then Exit;
  Cmd := Format('taskkill /f /im "%s" >nul 2>&1', [NomeExe]);
  ExecutarCmdOculto(Cmd);
end;

procedure IniciarPrograma(const CaminhoExeCompleto: string);
var
  SI: TStartupInfo;
  PI: TProcessInformation;
begin
  if not FileExists(CaminhoExeCompleto) then Exit;

  ZeroMemory(@SI, SizeOf(SI));
  SI.cb := SizeOf(SI);
  SI.dwFlags := STARTF_USESHOWWINDOW;
  SI.wShowWindow := SW_HIDE; // Inicia oculto também

  if CreateProcess(nil, PChar('"' + CaminhoExeCompleto + '"'),
                nil, nil, False, CREATE_NO_WINDOW,
                nil, nil, SI, PI) then
  begin
    CloseHandle(PI.hProcess);
    CloseHandle(PI.hThread);
  end;
end;

end.
