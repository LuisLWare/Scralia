  unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, LCLType, LCLIntf, Types, Process, IniFiles, Menus, BaseUnix,
  FPimage, IntfGraphics, GraphType
  {$IFDEF LCLGTK2}, gtk2, gdk2, gdk2pixbuf, glib2{$ENDIF};


type
  { Tipos y estructuras principales }

  TAppEntry = record
    Name: string;
    ExecCmd: string;
    Icon: TGraphic;
    LaunchCount: Integer;
    DefaultIconName: string;
    IconName: string;
    IconLoaded: Boolean;
  end;

  TFolderEntry = record
    Name: string;
    Color: TColor;
    AppKeys: array of string;
  end;

  TDisplayItemKind = (diApp, diFolder, diAddFolder, diAddAppToFolder);

  TDisplayItem = record
    Kind: TDisplayItemKind;
    Index: Integer;
  end;

  TFolderViewState = (fsNormal, fsFoldersRoot, fsFolderContent, fsFolderPickApp);

  TFileEntry = record
    Name: string;
    FullPath: string;
    IsDir: Boolean;
  end;

  TForm1 = class;

  { Ventana de configuración }

  TSettingsForm = class(TForm)
  private
    FadeTimer: TTimer;
    ScrollBox: TScrollBox;
    BtnChangeUser: TPanel;
    BtnChangeAvatar: TPanel;
    LblViewMode: TLabel;
    BtnModeList: TPanel;
    BtnModeIcons: TPanel;
    BtnModeGrid: TPanel;
    LblColors: TLabel;
    BtnBgColor: TPanel;
    BtnTextColor: TPanel;
    LblTransparency: TLabel;
    TrackTransparency: TTrackBar;
    LblPosition: TLabel;
    BtnPosLeft: TPanel;
    BtnPosCenter: TPanel;
    BtnPosRight: TPanel;
    LblHeight: TLabel;
    TrackHeight: TTrackBar;
    LblWidth: TLabel;
    TrackWidth: TTrackBar;
    LblFullscreen: TLabel;
    BtnFullscreenOff: TPanel;
    BtnFullscreenOn: TPanel;
    LblMostUsed: TLabel;
    BtnMostUsedOff: TPanel;
    BtnMostUsedOn: TPanel;
    BtnRestoreDefaults: TPanel;
    procedure BtnRestoreDefaultsClick(Sender: TObject);
    procedure BtnMostUsedClick(Sender: TObject);
    procedure UpdateMostUsedButtons;
    procedure BtnFullscreenClick(Sender: TObject);
    procedure UpdateFullscreenButtons;
    procedure TrackHeightChange(Sender: TObject);
    procedure TrackWidthChange(Sender: TObject);
    procedure BtnPosClick(Sender: TObject);
    procedure UpdatePosButtons;
    procedure TrackTransparencyChange(Sender: TObject);
    procedure BtnBgColorClick(Sender: TObject);
    procedure BtnTextColorClick(Sender: TObject);
    procedure BtnChangeAvatarClick(Sender: TObject);
    procedure FadeTimerTick(Sender: TObject);
    procedure BtnChangeUserClick(Sender: TObject);
    procedure BtnModeClick(Sender: TObject);
    procedure UpdateModeButtons;
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
  end;

  { Explorador lateral de archivos }

  TFileBrowserForm = class(TForm)
  private
    BrowserContainer: TPanel;
    HeaderPanel: TPanel;
    BtnBack: TPanel;
    BtnCloseFiles: TPanel;
    LblCurrentDir: TLabel;
    FileListBox: TListBox;
    FadeTimer: TTimer;
    CurrentDir: string;
    Entries: array of TFileEntry;
    procedure FadeTimerTick(Sender: TObject);
    procedure BtnBackClick(Sender: TObject);
    procedure BtnCloseClick(Sender: TObject);
    procedure FileListBoxDblClick(Sender: TObject);
    procedure FileListBoxKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FileListBoxDrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
    procedure LoadDirectory(const DirPath: string);
    procedure OpenSelectedEntry;
  public
    IsOpen: Boolean;
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
    procedure UpdatePlacementAndTheme;
    procedure OpenBrowser;
    procedure CloseBrowser;
  end;

  { Menú de energía (Apagar / Reiniciar / Suspender) }

  TPowerForm = class(TForm)
  private
    FadeTimer: TTimer;
    BtnShutdown: TPanel;
    BtnRestart: TPanel;
    BtnSuspend: TPanel;
    procedure FadeTimerTick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure BtnActionClick(Sender: TObject);
  public
    constructor CreateNew(AOwner: TComponent; Num: Integer = 0); override;
  end;

  { Lanzador principal (Scralia) }

  TForm1 = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    Edit1: TEdit;
    PanelMostUsed: TPanel;
    LblMostUsedTitle: TLabel;
    ScrollMostUsed: TScrollBox;
    PaintBoxMostUsed: TPaintBox;
    MostUsedPopupMenu: TPopupMenu;
    MenuItemRemoveMostUsed: TMenuItem;
    RightClickedMostUsedAppIdx: Integer;
    ListBox1: TListBox;
    MostUsedIdx: array of Integer;
    SelectedAppIdx: Integer;
    HoveredMostUsedPos: Integer;
    PanelUser: TPanel;
    ImgAvatar: TImage;
    LblUser: TLabel;
    BtnSettings: TPanel;
    IsOpeningSettings: Boolean;
    LauncherFadeTimer: TTimer;
    FocusTimer: TTimer;
    ShowTick: QWord;
    BtnFiles: TPanel;
    FileBrowserForm: TFileBrowserForm;
    AppPopupMenu: TPopupMenu;
    MenuItemChangeIcon: TMenuItem;
    MenuItemRestoreIcon: TMenuItem;
    AllApps: array of TAppEntry;
    DisplayItems: array of TDisplayItem;
    Folders: array of TFolderEntry;
    FolderState: TFolderViewState;
    ActiveFolderIdx: Integer;
    RightClickedFolderIdx: Integer;
    PanelFolderHeader: TPanel;
    BtnFolderBack: TPanel;
    LblFolderHeader: TLabel;
    BtnFolders: TPanel;
    FolderPopupMenu: TPopupMenu;
    MenuItemRenameFolder: TMenuItem;
    MenuItemFolderColor: TMenuItem;
    MenuItemDeleteFolder: TMenuItem;
    MenuItemRemoveFromFolder: TMenuItem;
    BtnPower: TPanel;
    procedure BtnPowerClick(Sender: TObject);
    procedure BtnPowerPaint(Sender: TObject);
    function GetEffectiveViewMode: Integer;
    procedure SetFolderState(NewState: TFolderViewState; FolderIdx: Integer = -1);
    procedure BtnFoldersClick(Sender: TObject);
    procedure BtnFolderBackClick(Sender: TObject);
    procedure LoadFolders;
    procedure SaveFolders;
    function FindAppIndexByKey(const Key: string): Integer;
    function FolderHasApp(FolderIdx: Integer; const AppKey: string): Boolean;
    procedure CreateNewFolder;
    procedure OpenFolder(FolderIdx: Integer);
    procedure EnterPickAppMode;
    procedure AddAppToActiveFolder(AppIdx: Integer);
    procedure ActivateSelectedDisplayItem;
    procedure MenuItemRenameFolderClick(Sender: TObject);
    procedure MenuItemFolderColorClick(Sender: TObject);
    procedure MenuItemDeleteFolderClick(Sender: TObject);
    procedure MenuItemRemoveFromFolderClick(Sender: TObject);
    function GetMostUsedColAt(X: Integer): Integer;
    procedure ScrollMostUsedResize(Sender: TObject);
    procedure MenuItemRemoveMostUsedClick(Sender: TObject);
    procedure PaintBoxMostUsedPaint(Sender: TObject);
    procedure PaintBoxMostUsedMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PaintBoxMostUsedMouseLeave(Sender: TObject);
    procedure PaintBoxMostUsedMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure LaunchAppByIndex(AppIdx: Integer);
    procedure AppPopupMenuPopup(Sender: TObject);
    procedure MenuItemRestoreIconClick(Sender: TObject);
    procedure MenuItemChangeIconClick(Sender: TObject);
    procedure BtnFilesClick(Sender: TObject);
    procedure LauncherFadeTimerTick(Sender: TObject);
    procedure FocusTimerTick(Sender: TObject);
    procedure BtnSettingsClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure Edit1Change(Sender: TObject);
    procedure Edit1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ListBox1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ListBox1DblClick(Sender: TObject);
    procedure ListBox1DrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
    procedure ScanDesktopFolder(const Folder: string; Ini: TIniFile);
    procedure ParseDesktopFile(const FilePath: string; Ini: TIniFile);
    procedure EnsureAppIcon(AppIdx: Integer);
    function LoadAppIcon(const IconName: string): TGraphic;
    function CleanExec(const RawExec: string): string;
    procedure FilterApps(const Query: string);
    procedure SelectApp(NewIdx: Integer);
  protected
    procedure CreateWnd; override;
  public
    ShowMostUsed: Boolean;
    ViewMode: Integer;     // 0 = Lista, 1 = Solo iconos, 2 = Iconos y texto
    MenuPosition: Integer; // 0 = Izquierda, 1 = Centro, 2 = Derecha
    MenuHeightPct: Integer;
    MenuWidthPct: Integer;
    FullscreenMode: Boolean;
    BgColor: TColor;
    TextColor: TColor;
    Transparency: Integer;
    CurrentAvatarPath: string;
    procedure ShowLauncher;
    procedure HideLauncher;
    function GetTargetAlpha: Byte;
    procedure ApplyTheme;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure CenterUserPanel;
    procedure LoadAvatar(const ImgPath: string);
    procedure ApplyViewMode(NewMode: Integer);
    function GetColumnCount: Integer;
    procedure UpdateMostUsedPanel;
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ Utilidades generales y dibujo gráfico }

type
  TStrArr = array of string;
  TIconDirType = (idtThreshold, idtFixed, idtScaled);

  TIconSubDir = record
    RelPath: string;
    Size: Integer;
    Scale: Integer;
    DirType: TIconDirType;
    MinSize: Integer;
    MaxSize: Integer;
    Threshold: Integer;
    IsApps: Boolean;
    IsSymbolic: Boolean;
    FullDirs: TStrArr;
  end;

  TThemeInfo = record
    Name: string;
    Loaded: Boolean;
    Inherits: TStrArr;
    SubDirs: array of TIconSubDir;
  end;

var
  GIconSystemReady: Boolean = False;
  GIconBaseDirs: TStrArr;
  GPixmapDirs: TStrArr;
  GPriorityThemes: TStrArr;
  GAllInstalledThemes: TStrArr;
  GThemes: array of TThemeInfo;
  GActiveThemeKey: string = 'system';
  GIconPathCache: TStringList = nil;
  GSeenDesktopIds: TStringList = nil;
  GLocaleReady: Boolean = False;
  GUserLocaleFull: string = '';
  GUserLocaleLang: string = '';

function IsRegularOrLinkFile(const P: string): Boolean;
begin
  Result := FileExists(P) and (not DirectoryExists(P));
end;

function GetConfigDir: string;
var
  CfgHome: string;
begin
  CfgHome := Trim(GetEnvironmentVariable('XDG_CONFIG_HOME'));
  if (CfgHome <> '') and (CfgHome[1] = '/') then
    Result := IncludeTrailingPathDelimiter(CfgHome) + 'scralia/'
  else
    Result := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.config/scralia/';
  ForceDirectories(Result);
end;

function GetPidFilePath: string;
var
  RuntimeDir, UserTag: string;
begin
  UserTag := Trim(GetEnvironmentVariable('USER'));
  if UserTag = '' then
    UserTag := IntToStr(fpGetuid);

  RuntimeDir := Trim(GetEnvironmentVariable('XDG_RUNTIME_DIR'));
  if (RuntimeDir <> '') and (RuntimeDir[1] = '/') and DirectoryExists(RuntimeDir) then
    Result := IncludeTrailingPathDelimiter(RuntimeDir) + 'scralia_' + UserTag + '.pid'
  else
    Result := '/tmp/scralia_' + UserTag + '.pid';
end;

function MakeCacheFileName(const Name: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(Name) do
    if Name[I] in ['a'..'z', 'A'..'Z', '0'..'9', '-', '_', '.'] then
      Result := Result + Name[I]
    else
      Result := Result + '_';
end;

function StripKnownIconExt(const Name: string): string;
var
  LowName, Ext: string;
begin
  LowName := LowerCase(Name);
  if (Length(LowName) > 7) and (Copy(LowName, Length(LowName) - 6, 7) = '.svg.gz') then
  begin
    Result := Copy(Name, 1, Length(Name) - 7);
    Exit;
  end;
  Ext := ExtractFileExt(LowName);
  if (Ext = '.png') or (Ext = '.xpm') or (Ext = '.svg') or (Ext = '.svgz') or (Ext = '.ico') then
    Result := Copy(Name, 1, Length(Name) - Length(Ext))
  else
    Result := Name;
end;

procedure AddUniqueStr(var Arr: TStrArr; const S: string);
var
  I: Integer;
begin
  if S = '' then Exit;
  for I := 0 to High(Arr) do
    if Arr[I] = S then Exit;
  SetLength(Arr, Length(Arr) + 1);
  Arr[High(Arr)] := S;
end;

procedure AddUniqueExistingDir(var Arr: TStrArr; const Dir: string);
var
  CleanDir: string;
begin
  if Dir = '' then Exit;
  CleanDir := IncludeTrailingPathDelimiter(Dir);
  if DirectoryExists(CleanDir) then
    AddUniqueStr(Arr, CleanDir);
end;

function SplitDelimited(const S: string; Delim: Char): TStrArr;
var
  I, StartPos: Integer;
  Token: string;
begin
  SetLength(Result, 0);
  StartPos := 1;
  for I := 1 to Length(S) + 1 do
    if (I > Length(S)) or (S[I] = Delim) then
    begin
      Token := Trim(Copy(S, StartPos, I - StartPos));
      if Token <> '' then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := Token;
      end;
      StartPos := I + 1;
    end;
end;

function GetXdgDataDirs: TStrArr;
var
  HomeDir, DataHome, DataDirs: string;
  Parts: TStrArr;
  I: Integer;
begin
  SetLength(Result, 0);
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));

  DataHome := Trim(GetEnvironmentVariable('XDG_DATA_HOME'));
  if (DataHome <> '') and (DataHome[1] = '/') then
    AddUniqueStr(Result, IncludeTrailingPathDelimiter(DataHome))
  else if HomeDir <> '/' then
    AddUniqueStr(Result, HomeDir + '.local/share/');

  DataDirs := GetEnvironmentVariable('XDG_DATA_DIRS');
  if Trim(DataDirs) = '' then
    DataDirs := '/usr/local/share:/usr/share';

  Parts := SplitDelimited(DataDirs, ':');
  for I := 0 to High(Parts) do
    if Parts[I][1] = '/' then
      AddUniqueStr(Result, IncludeTrailingPathDelimiter(Parts[I]));

  // Respaldos estándar (por si un WM minimalista no exporta XDG_DATA_DIRS completo)
  AddUniqueStr(Result, '/usr/local/share/');
  AddUniqueStr(Result, '/usr/share/');
  if HomeDir <> '/' then
    AddUniqueStr(Result, HomeDir + '.local/share/flatpak/exports/share/');
  AddUniqueStr(Result, '/var/lib/flatpak/exports/share/');
end;

function GetDesktopAppDirs: TStrArr;
var
  DataDirs: TStrArr;
  I: Integer;
begin
  SetLength(Result, 0);
  DataDirs := GetXdgDataDirs;
  for I := 0 to High(DataDirs) do
    AddUniqueExistingDir(Result, DataDirs[I] + 'applications/');
  AddUniqueExistingDir(Result, '/var/lib/snapd/desktop/applications/');
end;

procedure InitUserLocale;
var
  Raw: string;
  P: Integer;
begin
  if GLocaleReady then Exit;
  GLocaleReady := True;

  Raw := Trim(GetEnvironmentVariable('LC_ALL'));
  if Raw = '' then Raw := Trim(GetEnvironmentVariable('LC_MESSAGES'));
  if Raw = '' then Raw := Trim(GetEnvironmentVariable('LANG'));

  P := Pos('.', Raw);
  if P > 0 then Raw := Copy(Raw, 1, P - 1);
  P := Pos('@', Raw);
  if P > 0 then Raw := Copy(Raw, 1, P - 1);

  if (Raw = '') or (UpperCase(Raw) = 'C') or (UpperCase(Raw) = 'POSIX') then
  begin
    GUserLocaleFull := '';
    GUserLocaleLang := '';
    Exit;
  end;

  GUserLocaleFull := Raw;
  P := Pos('_', Raw);
  if P > 1 then
    GUserLocaleLang := Copy(Raw, 1, P - 1)
  else
    GUserLocaleLang := Raw;
end;

function StripQuotes(const S: string): string;
begin
  Result := Trim(S);
  if (Length(Result) >= 2) and
     (((Result[1] = '"') and (Result[Length(Result)] = '"')) or
      ((Result[1] = '''') and (Result[Length(Result)] = ''''))) then
    Result := Trim(Copy(Result, 2, Length(Result) - 2));
end;

procedure ReadIniIconTheme(const FilePath, Section, Key: string);
var
  Ini: TMemIniFile;
  Val: string;
begin
  if not IsRegularOrLinkFile(FilePath) then Exit;
  try
    Ini := TMemIniFile.Create(FilePath);
    try
      Val := StripQuotes(Ini.ReadString(Section, Key, ''));
      if Val <> '' then AddUniqueStr(GPriorityThemes, Val);
    finally
      Ini.Free;
    end;
  except
  end;
end;

procedure ParseGtkRc2IconTheme(const FilePath: string);
var
  SL: TStringList;
  I, EqPos: Integer;
  Line, Val: string;
begin
  if not IsRegularOrLinkFile(FilePath) then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(FilePath);
    except
      Exit;
    end;
    for I := 0 to SL.Count - 1 do
    begin
      Line := Trim(SL[I]);
      if (Line = '') or (Line[1] = '#') then Continue;
      if Pos('gtk-icon-theme-name', LowerCase(Line)) = 1 then
      begin
        EqPos := Pos('=', Line);
        if EqPos > 0 then
        begin
          Val := StripQuotes(Copy(Line, EqPos + 1, MaxInt));
          if Val <> '' then AddUniqueStr(GPriorityThemes, Val);
        end;
      end;
    end;
  finally
    SL.Free;
  end;
end;

procedure ParseXfceIconTheme(const FilePath: string);
var
  SL: TStringList;
  I, P, Q: Integer;
  Line, Val: string;
begin
  if not IsRegularOrLinkFile(FilePath) then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(FilePath);
    except
      Exit;
    end;
    for I := 0 to SL.Count - 1 do
    begin
      Line := SL[I];
      if Pos('name="IconThemeName"', Line) > 0 then
      begin
        P := Pos('value="', Line);
        if P > 0 then
        begin
          Inc(P, 7);
          Q := Pos('"', Copy(Line, P, MaxInt));
          if Q > 1 then
          begin
            Val := Trim(Copy(Line, P, Q - 1));
            if Val <> '' then AddUniqueStr(GPriorityThemes, Val);
          end;
        end;
      end;
    end;
  finally
    SL.Free;
  end;
end;

procedure InitIconSystem;
const
  PreferredCommon: array[0..12] of string = (
    'Adwaita', 'gnome', 'Yaru', 'Mint-Y', 'Mint-L', 'Mint-X',
    'Papirus', 'breeze', 'elementary-xfce', 'Numix', 'Numix-Circle',
    'Tango', 'Oxygen'
  );
var
  DataDirs, Discovered: TStrArr;
  HomeDir, CfgBase: string;
  I, J: Integer;
  SR: TSearchRec;
  HasHighContrast: Boolean;
begin
  if GIconSystemReady then Exit;
  GIconSystemReady := True;

   if GIconPathCache = nil then
  begin
    GIconPathCache := TStringList.Create;
    GIconPathCache.CaseSensitive := True;
  end;


  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  CfgBase := Trim(GetEnvironmentVariable('XDG_CONFIG_HOME'));
  if (CfgBase <> '') and (CfgBase[1] = '/') then
    CfgBase := IncludeTrailingPathDelimiter(CfgBase)
  else
    CfgBase := HomeDir + '.config/';

  // 1) Rutas base de temas y pixmaps según especificación XDG
  SetLength(GIconBaseDirs, 0);
  SetLength(GPixmapDirs, 0);
  DataDirs := GetXdgDataDirs;

  // Primer dir de datos del usuario ($XDG_DATA_HOME/icons), luego ~/.icons (legacy)
  if Length(DataDirs) > 0 then
    AddUniqueExistingDir(GIconBaseDirs, DataDirs[0] + 'icons/');
  if HomeDir <> '/' then
    AddUniqueExistingDir(GIconBaseDirs, HomeDir + '.icons/');
  for I := 1 to High(DataDirs) do
    AddUniqueExistingDir(GIconBaseDirs, DataDirs[I] + 'icons/');

  for I := 0 to High(DataDirs) do
    AddUniqueExistingDir(GPixmapDirs, DataDirs[I] + 'pixmaps/');

  // 2) Detección del tema activo sin ejecutar programas externos
  SetLength(GPriorityThemes, 0);
  ReadIniIconTheme(CfgBase + 'gtk-3.0/settings.ini', 'Settings', 'gtk-icon-theme-name');
  ReadIniIconTheme(CfgBase + 'gtk-4.0/settings.ini', 'Settings', 'gtk-icon-theme-name');
  ParseGtkRc2IconTheme(HomeDir + '.gtkrc-2.0.mine');
  ParseGtkRc2IconTheme(HomeDir + '.gtkrc-2.0');
  ReadIniIconTheme(CfgBase + 'kdeglobals', 'Icons', 'Theme');
  ParseXfceIconTheme(CfgBase + 'xfce4/xfconf/xfce-perchannel-xml/xsettings.xml');

  if Length(GPriorityThemes) > 0 then
    GActiveThemeKey := MakeCacheFileName(GPriorityThemes[0])
  else
    GActiveThemeKey := 'system';
  if GActiveThemeKey = '' then GActiveThemeKey := 'system';

  AddUniqueStr(GPriorityThemes, 'default');
  AddUniqueStr(GPriorityThemes, 'hicolor');

  // 3) Lista de todos los temas instalados con index.theme (para respaldo total)
  SetLength(Discovered, 0);
  for I := 0 to High(GIconBaseDirs) do
    if FindFirst(GIconBaseDirs[I] + '*', faDirectory, SR) = 0 then
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        if ((SR.Attr and faDirectory) <> 0) and
           IsRegularOrLinkFile(GIconBaseDirs[I] + SR.Name + '/index.theme') then
          AddUniqueStr(Discovered, SR.Name);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;

  SetLength(GAllInstalledThemes, 0);
  HasHighContrast := False;
  for I := 0 to High(PreferredCommon) do
    for J := 0 to High(Discovered) do
      if Discovered[J] = PreferredCommon[I] then
        AddUniqueStr(GAllInstalledThemes, Discovered[J]);

  for I := 0 to High(Discovered) do
  begin
    if (Discovered[I] = 'hicolor') or (Discovered[I] = 'default') then Continue;
    if LowerCase(Discovered[I]) = 'highcontrast' then
    begin
      HasHighContrast := True;
      Continue;
    end;
    AddUniqueStr(GAllInstalledThemes, Discovered[I]);
  end;

  if HasHighContrast then
    AddUniqueStr(GAllInstalledThemes, 'HighContrast');
end;

function LoadThemeInfo(const ThemeName: string): Integer;
var
  I, B, N, SubCnt: Integer;
  IndexPath, DirsRaw, ScaledRaw, Combined, InhRaw, RelPath, TypeStr, Ctx, FullSub: string;
  Ini: TMemIniFile;
  Parts: TStrArr;
  SeenDirs: TStringList;
  Sub: TIconSubDir;

  procedure AddFallbackHicolorSub(const Rel: string; ASize: Integer; AType: TIconDirType;
    AIsApps: Boolean);
  var
    KB, SC: Integer;
    CandDir: string;
    FoundDirs: TStrArr;
  begin
    SetLength(FoundDirs, 0);
    for KB := 0 to High(GIconBaseDirs) do
    begin
      CandDir := GIconBaseDirs[KB] + 'hicolor/' + Rel + '/';
      if DirectoryExists(CandDir) then
        AddUniqueStr(FoundDirs, CandDir);
    end;
    if Length(FoundDirs) = 0 then Exit;
    SC := Length(GThemes[Result].SubDirs);
    SetLength(GThemes[Result].SubDirs, SC + 1);
    GThemes[Result].SubDirs[SC].RelPath := Rel;
    GThemes[Result].SubDirs[SC].Size := ASize;
    GThemes[Result].SubDirs[SC].Scale := 1;
    GThemes[Result].SubDirs[SC].DirType := AType;
    GThemes[Result].SubDirs[SC].MinSize := 1;
    GThemes[Result].SubDirs[SC].MaxSize := 512;
    GThemes[Result].SubDirs[SC].Threshold := 2;
    GThemes[Result].SubDirs[SC].IsApps := AIsApps;
    GThemes[Result].SubDirs[SC].IsSymbolic := False;
    GThemes[Result].SubDirs[SC].FullDirs := FoundDirs;
  end;

begin
  for I := 0 to High(GThemes) do
    if GThemes[I].Name = ThemeName then
    begin
      Result := I;
      Exit;
    end;

  Result := Length(GThemes);
  SetLength(GThemes, Result + 1);
  GThemes[Result].Name := ThemeName;
  GThemes[Result].Loaded := True;
  SetLength(GThemes[Result].Inherits, 0);
  SetLength(GThemes[Result].SubDirs, 0);

  IndexPath := '';
  for B := 0 to High(GIconBaseDirs) do
  begin
    FullSub := GIconBaseDirs[B] + ThemeName + '/index.theme';
    if IsRegularOrLinkFile(FullSub) then
    begin
      IndexPath := FullSub;
      Break;
    end;
  end;

  if IndexPath <> '' then
  try
    Ini := TMemIniFile.Create(IndexPath);
    SeenDirs := TStringList.Create;
    try
      SeenDirs.Sorted := True;
      SeenDirs.CaseSensitive := True;
      SeenDirs.Duplicates := dupIgnore;

      InhRaw := Ini.ReadString('Icon Theme', 'Inherits', '');
      Parts := SplitDelimited(InhRaw, ',');
      for I := 0 to High(Parts) do
        if (Parts[I] <> '') and (Parts[I] <> ThemeName) then
          AddUniqueStr(GThemes[Result].Inherits, Parts[I]);

      DirsRaw := Ini.ReadString('Icon Theme', 'Directories', '');
      ScaledRaw := Ini.ReadString('Icon Theme', 'ScaledDirectories', '');
      if (DirsRaw <> '') and (ScaledRaw <> '') then
        Combined := DirsRaw + ',' + ScaledRaw
      else
        Combined := DirsRaw + ScaledRaw;

      Parts := SplitDelimited(Combined, ',');
      for I := 0 to High(Parts) do
      begin
        RelPath := Trim(Parts[I]);
        while (RelPath <> '') and (RelPath[1] = '/') do Delete(RelPath, 1, 1);
        while (RelPath <> '') and (RelPath[Length(RelPath)] = '/') do Delete(RelPath, Length(RelPath), 1);
        if RelPath = '' then Continue;
        if SeenDirs.IndexOf(RelPath) >= 0 then Continue;
        SeenDirs.Add(RelPath);

        SetLength(Sub.FullDirs, 0);
        for B := 0 to High(GIconBaseDirs) do
        begin
          FullSub := GIconBaseDirs[B] + ThemeName + '/' + RelPath + '/';
          if DirectoryExists(FullSub) then
            AddUniqueStr(Sub.FullDirs, FullSub);
        end;
        if Length(Sub.FullDirs) = 0 then Continue;

        Sub.RelPath := RelPath;
        Sub.Size := Ini.ReadInteger(RelPath, 'Size', 0);
        Sub.Scale := Ini.ReadInteger(RelPath, 'Scale', 1);
        if Sub.Scale <= 0 then Sub.Scale := 1;

        TypeStr := LowerCase(Trim(Ini.ReadString(RelPath, 'Type', 'Threshold')));
        if TypeStr = 'fixed' then
          Sub.DirType := idtFixed
        else if TypeStr = 'scaled' then
          Sub.DirType := idtScaled
        else
          Sub.DirType := idtThreshold;

        Sub.MinSize := Ini.ReadInteger(RelPath, 'MinSize', Sub.Size);
        Sub.MaxSize := Ini.ReadInteger(RelPath, 'MaxSize', Sub.Size);
        Sub.Threshold := Ini.ReadInteger(RelPath, 'Threshold', 2);

        Ctx := LowerCase(Trim(Ini.ReadString(RelPath, 'Context', '')));
        Sub.IsApps := (Ctx = 'applications') or (Pos('apps', LowerCase(RelPath)) > 0);
        Sub.IsSymbolic := (Pos('symbolic', LowerCase(RelPath)) > 0) or (Pos('symbolic', Ctx) > 0);

        SubCnt := Length(GThemes[Result].SubDirs);
        SetLength(GThemes[Result].SubDirs, SubCnt + 1);
        GThemes[Result].SubDirs[SubCnt] := Sub;
      end;
    finally
      SeenDirs.Free;
      Ini.Free;
    end;
  except
  end;

  if (ThemeName = 'hicolor') and (Length(GThemes[Result].SubDirs) = 0) then
  begin
    AddFallbackHicolorSub('48x48/apps', 48, idtThreshold, True);
    AddFallbackHicolorSub('scalable/apps', 128, idtScaled, True);
    AddFallbackHicolorSub('64x64/apps', 64, idtThreshold, True);
    AddFallbackHicolorSub('128x128/apps', 128, idtThreshold, True);
    AddFallbackHicolorSub('256x256/apps', 256, idtThreshold, True);
    AddFallbackHicolorSub('32x32/apps', 32, idtThreshold, True);
    AddFallbackHicolorSub('24x24/apps', 24, idtThreshold, True);
    AddFallbackHicolorSub('16x16/apps', 16, idtThreshold, True);
  end;
  N := Length(GThemes[Result].SubDirs);
  if N < 0 then Exit;
end;

function DirSizeDistance(const D: TIconSubDir; TargetSize: Integer): Integer;
begin
  case D.DirType of
    idtFixed:
      Result := Abs(D.Size - TargetSize);
    idtScaled:
      begin
        if TargetSize < D.MinSize then
          Result := D.MinSize - TargetSize
        else if TargetSize > D.MaxSize then
          Result := TargetSize - D.MaxSize
        else
          Result := 0;
      end;
    idtThreshold:
      begin
        if TargetSize < (D.Size - D.Threshold) then
          Result := (D.Size - D.Threshold) - TargetSize
        else if TargetSize > (D.Size + D.Threshold) then
          Result := TargetSize - (D.Size + D.Threshold)
        else
          Result := 0;
      end;
  else
    Result := 5000;
  end;
end;

function FindIconInTheme(ThemeIdx: Integer; const IconName: string;
  TargetSize: Integer; AllowSymbolic: Boolean): string;
const
  NormExts: array[0..3] of string = ('.png', '.svg', '.svgz', '.xpm');
  SymExts: array[0..4] of string = ('.png', '.svg', '.svgz', '.xpm', '.symbolic.png');
var
  I, B, E, Score, BestScore, MaxE: Integer;
  Candidate, Ext: string;
  D: TIconSubDir;
  FoundHere: Boolean;
begin
  Result := '';
  BestScore := MaxInt;
  if AllowSymbolic then MaxE := High(SymExts) else MaxE := High(NormExts);

  for I := 0 to High(GThemes[ThemeIdx].SubDirs) do
  begin
    D := GThemes[ThemeIdx].SubDirs[I];
    if (not AllowSymbolic) and D.IsSymbolic then Continue;

    Score := DirSizeDistance(D, TargetSize) * 10;
    if D.DirType = idtScaled then Inc(Score, 1);
    if D.Scale > 1 then Inc(Score, 5);
    if (D.Size <= 0) and (D.DirType <> idtScaled) then Inc(Score, 5000);
    if (D.Size > 0) and (D.Size < 24) and (D.DirType <> idtScaled) then Inc(Score, 2000);
    if not D.IsApps then Inc(Score, 5000);
    if D.IsSymbolic then Inc(Score, 20000);

    if Score >= BestScore then Continue;

       for B := 0 to High(D.FullDirs) do
    begin
      FoundHere := False;
      for E := 0 to MaxE do
      begin
        if AllowSymbolic then Ext := SymExts[E] else Ext := NormExts[E];
        Candidate := D.FullDirs[B] + IconName + Ext;
        if IsRegularOrLinkFile(Candidate) then
        begin
          Result := Candidate;
          BestScore := Score;
          if BestScore = 0 then Exit;
          FoundHere := True;
          Break;
        end;
       end;
      if FoundHere then Break;
    end;
  end;
end;

function LookupIconInThemeTree(const ThemeName, IconName: string;
  TargetSize: Integer; AllowSymbolic: Boolean; Visited: TStringList): string;
var
  TIdx, I: Integer;
  InhCopy: TStrArr;
begin
  Result := '';
  if (ThemeName = '') or (Visited.IndexOf(ThemeName) >= 0) then Exit;
  Visited.Add(ThemeName);

  TIdx := LoadThemeInfo(ThemeName);
  if TIdx < 0 then Exit;

  if Length(GThemes[TIdx].SubDirs) > 0 then
  begin
    Result := FindIconInTheme(TIdx, IconName, TargetSize, AllowSymbolic);
    if Result <> '' then Exit;
  end;

  SetLength(InhCopy, Length(GThemes[TIdx].Inherits));
  for I := 0 to High(GThemes[TIdx].Inherits) do
    InhCopy[I] := GThemes[TIdx].Inherits[I];

  for I := 0 to High(InhCopy) do
  begin
    Result := LookupIconInThemeTree(InhCopy[I], IconName, TargetSize, AllowSymbolic, Visited);
    if Result <> '' then Exit;
  end;
end;

function FindIconInPixmaps(const IconName: string): string;
const
  Exts: array[0..3] of string = ('.png', '.svg', '.svgz', '.xpm');
var
  I, E: Integer;
  Cand: string;
begin
  Result := '';
  for I := 0 to High(GPixmapDirs) do
    for E := Low(Exts) to High(Exts) do
    begin
      Cand := GPixmapDirs[I] + IconName + Exts[E];
      if IsRegularOrLinkFile(Cand) then
      begin
        Result := Cand;
        Exit;
      end;
    end;
end;

function ResolveFreedesktopIcon(const BareName: string; TargetSize: Integer): string;
var
  Visited: TStringList;
  I: Integer;
  LowName, SymName: string;
begin
  Result := '';
  if BareName = '' then Exit;
  InitIconSystem;

  Visited := TStringList.Create;
  try
    Visited.Sorted := True;
    Visited.CaseSensitive := True;
    Visited.Duplicates := dupIgnore;

    // Pasada 1: temas activos/heredados -> default -> hicolor -> pixmaps
    for I := 0 to High(GPriorityThemes) do
    begin
      Result := LookupIconInThemeTree(GPriorityThemes[I], BareName, TargetSize, False, Visited);
      if Result <> '' then Exit;
    end;

    Result := FindIconInPixmaps(BareName);
    if Result <> '' then Exit;

    // Pasada 2: resto de temas instalados en el sistema (sin símbolos)
    for I := 0 to High(GAllInstalledThemes) do
    begin
      Result := LookupIconInThemeTree(GAllInstalledThemes[I], BareName, TargetSize, False, Visited);
      if Result <> '' then Exit;
    end;

    // Pasada 3a: variante en minúsculas (por diferencias de mayúsculas en .desktop)
    LowName := LowerCase(BareName);
    if LowName <> BareName then
    begin
      Visited.Clear;
      for I := 0 to High(GPriorityThemes) do
      begin
        Result := LookupIconInThemeTree(GPriorityThemes[I], LowName, TargetSize, False, Visited);
        if Result <> '' then Exit;
      end;
      Result := FindIconInPixmaps(LowName);
      if Result <> '' then Exit;
      for I := 0 to High(GAllInstalledThemes) do
      begin
        Result := LookupIconInThemeTree(GAllInstalledThemes[I], LowName, TargetSize, False, Visited);
        if Result <> '' then Exit;
      end;
    end;

    // Pasada 3b: iconos simbólicos (-symbolic.svg / .symbolic.png) como último recurso
    Visited.Clear;
    SymName := BareName + '-symbolic';
    for I := 0 to High(GPriorityThemes) do
    begin
      Result := LookupIconInThemeTree(GPriorityThemes[I], SymName, TargetSize, True, Visited);
      if Result <> '' then Exit;
    end;

    Visited.Clear;
    for I := 0 to High(GPriorityThemes) do
    begin
      Result := LookupIconInThemeTree(GPriorityThemes[I], BareName, TargetSize, True, Visited);
      if Result <> '' then Exit;
    end;
  finally
    Visited.Free;
  end;
end;


function GetConfigFilePath: string;
begin
  Result := GetConfigDir + 'settings.ini';
end;

function MakeAppKey(const AppName, ExecCmd: string): string;
var
  S: string;
  I: Integer;
begin
  S := LowerCase(AppName + '_' + ExecCmd);
  Result := '';
  for I := 1 to Length(S) do
    if S[I] in ['a'..'z', '0'..'9'] then
      Result := Result + S[I]
    else
      Result := Result + '_';
end;

function AdjustShade(C: TColor; Amount: Integer): TColor;
var
  RGB: TColor;
  R, G, B, Dir: Integer;
begin
  RGB := ColorToRGB(C);
  R := Red(RGB);
  G := Green(RGB);
  B := Blue(RGB);
  if (R + G + B) div 3 < 128 then Dir := 1 else Dir := -1;
  R := R + (Amount * Dir); if R < 0 then R := 0; if R > 255 then R := 255;
  G := G + (Amount * Dir); if G < 0 then G := 0; if G > 255 then G := 255;
  B := B + (Amount * Dir); if B < 0 then B := 0; if B > 255 then B := 255;
  Result := RGBToColor(R, G, B);
end;

function FitTextToWidth(ACanvas: TCanvas; const S: string; MaxW: Integer): string;
var
  T: string;
begin
  if MaxW <= 8 then
  begin
    Result := '';
    Exit;
  end;
  Result := S;
  if ACanvas.TextWidth(Result) <= MaxW then Exit;
  T := S;
  while (Length(T) > 1) and (ACanvas.TextWidth(T + '...') > MaxW) do
    Delete(T, Length(T), 1);
  Result := T + '...';
end;

procedure DrawFolderIcon(ACanvas: TCanvas; X, Y, Size: Integer; FolderColor: TColor);
var
  TabW, TabH, BodyTop: Integer;
begin
  TabW := Round(Size * 0.44);
  TabH := Round(Size * 0.18);
  BodyTop := Y + Round(Size * 0.24);

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := AdjustShade(FolderColor, -22);
  ACanvas.FillRect(Rect(X + 2, Y + Round(Size * 0.12), X + 2 + TabW, BodyTop + 2));

  ACanvas.Brush.Color := FolderColor;
  ACanvas.FillRect(Rect(X + 2, BodyTop, X + Size - 2, Y + Size - Round(Size * 0.12)));

  ACanvas.Brush.Color := AdjustShade(FolderColor, 26);
  ACanvas.FillRect(Rect(X + 2, BodyTop, X + Size - 2, BodyTop + 2));
end;

procedure DrawPlusIcon(ACanvas: TCanvas; X, Y, Size: Integer; BgShade, LineColor: TColor);
var
  CX, CY, HalfArm: Integer;
begin
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := BgShade;
  ACanvas.FillRect(Rect(X, Y, X + Size, Y + Size));

  CX := X + (Size div 2);
  CY := Y + (Size div 2);
  HalfArm := Size div 4;

  ACanvas.Brush.Color := LineColor;
  ACanvas.FillRect(Rect(CX - HalfArm, CY - 1, CX + HalfArm + 1, CY + 2));
  ACanvas.FillRect(Rect(CX - 1, CY - HalfArm, CX + 2, CY + HalfArm + 1));
end;

{ Instancia única y señales POSIX (SIGUSR1 / SIGTERM) }

var
  WakeUpRequested: Boolean = False;
  QuitRequested: Boolean = False;

procedure HandlePosixSignal(sig: cint); cdecl;
begin
  if sig = SIGUSR1 then
    WakeUpRequested := True
  else if (sig = SIGTERM) or (sig = SIGINT) then
    QuitRequested := True;
  FpSignal(sig, SignalHandler(@HandlePosixSignal));
end;

procedure InstallSignalHandlers;
begin
  FpSignal(SIGUSR1, SignalHandler(@HandlePosixSignal));
  FpSignal(SIGTERM, SignalHandler(@HandlePosixSignal));
  FpSignal(SIGINT, SignalHandler(@HandlePosixSignal));
end;

procedure EnsureSingleInstance;
var
  PidFile: string;
  SL: TStringList;
  OldPid: Integer;
  WantQuit: Boolean;
begin
  WantQuit := (LowerCase(Trim(ParamStr(1))) = '--quit');
  PidFile := GetPidFilePath;


  if FileExists(PidFile) then
  begin
    SL := TStringList.Create;
    try
      try
        SL.LoadFromFile(PidFile);
        if SL.Count > 0 then
        begin
          OldPid := StrToIntDef(Trim(SL[0]), 0);
          if (OldPid > 0) and (OldPid <> fpGetPid) and DirectoryExists('/proc/' + IntToStr(OldPid)) then
          begin
            if WantQuit then
            begin
              fpKill(OldPid, SIGTERM);
              Halt(0);
            end
            else if fpKill(OldPid, SIGUSR1) = 0 then
              Halt(0); // Despierta la instancia activa en RAM y cierra esta
          end;
        end;
      except
      end;
    finally
      SL.Free;
    end;
  end;

  if WantQuit then
    Halt(0);

  SL := TStringList.Create;
  try
    SL.Add(IntToStr(fpGetPid));
    SL.SaveToFile(PidFile);
  finally
    SL.Free;
  end;

  InstallSignalHandlers;
end;

{ TForm1 - Inicialización y ciclo de ventana }

destructor TForm1.Destroy;
var
  PidFile: string;
  SL: TStringList;
begin
  FreeAndNil(GIconPathCache);
  PidFile := GetPidFilePath;
  if FileExists(PidFile) then
  begin
    SL := TStringList.Create;
    try
      try
        SL.LoadFromFile(PidFile);
        if (SL.Count > 0) and (StrToIntDef(Trim(SL[0]), 0) = fpGetPid) then
          DeleteFile(PidFile);
      except
      end;
    finally
      SL.Free;
    end;
  end;
  inherited Destroy;
end;


procedure TForm1.CreateWnd;
begin
  inherited CreateWnd;
  {$IFDEF LCLGTK2}
  gtk_window_set_type_hint(PGtkWindow(Handle), GDK_WINDOW_TYPE_HINT_UTILITY);
  gtk_window_set_skip_taskbar_hint(PGtkWindow(Handle), True);
  gtk_window_set_skip_pager_hint(PGtkWindow(Handle), True);
  {$ENDIF}
end;

procedure TForm1.HideLauncher;
var
  I: Integer;
begin
  LauncherFadeTimer.Enabled := False;
  if FileBrowserForm <> nil then
  begin
    FileBrowserForm.CloseBrowser;
    FreeAndNil(FileBrowserForm);
  end;
  Self.Hide;

  // Libera iconos de RAM al ocultar el menú
  for I := 0 to High(AllApps) do
    if AllApps[I].Icon <> nil then
    begin
      FreeAndNil(AllApps[I].Icon);
      AllApps[I].IconLoaded := False;
    end;
end;

procedure TForm1.ShowLauncher;
begin
  if Visible then
  begin
    if (GetTickCount64 - ShowTick) > 350 then
      HideLauncher;
    Exit;
  end;

  Edit1.Text := '';
  SetFolderState(fsNormal, -1);
  ShowTick := GetTickCount64;
  Self.Show;

  {$IFDEF LCLGTK2}
  gtk_window_present(PGtkWindow(Handle));
  {$ENDIF}
  Application.BringToFront;
  Edit1.SetFocus;
end;

constructor TForm1.Create(AOwner: TComponent);
var
  Ini: TIniFile;
  SavedUser: string;
  AppDirs: TStrArr;
  I: Integer;
begin
  EnsureSingleInstance;
  inherited Create(AOwner);

  Position := poDesigned;
  BorderStyle := bsNone;
  FormStyle := fsSystemStayOnTop;
  ShowInTaskBar := stNever;

  Self.OnShow := @FormShow;
  Self.OnDeactivate := @FormDeactivate;

  Caption := 'Scralia';
  Color := $00222222;
  BorderWidth := 8;

  // Carga de configuración e indexado de aplicaciones
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    FullscreenMode := Ini.ReadBool('Appearance', 'Fullscreen', False);
    MenuWidthPct := Ini.ReadInteger('Appearance', 'WidthPct', 50);
    MenuHeightPct := Ini.ReadInteger('Appearance', 'HeightPct', 100);
    SavedUser := Ini.ReadString('Profile', 'UserName', '');
    CurrentAvatarPath := Ini.ReadString('Profile', 'Avatar', '');
    ViewMode := Ini.ReadInteger('Appearance', 'ViewMode', 0);
    BgColor := TColor(Ini.ReadInteger('Appearance', 'BgColor', $00222222));
    TextColor := TColor(Ini.ReadInteger('Appearance', 'TextColor', clWhite));
    Transparency := Ini.ReadInteger('Appearance', 'Transparency', 0);
    MenuPosition := Ini.ReadInteger('Appearance', 'Position', 0);
    ShowMostUsed := Ini.ReadBool('Appearance', 'ShowMostUsed', False);

        AppDirs := GetDesktopAppDirs;
    GSeenDesktopIds := TStringList.Create;
    GSeenDesktopIds.Sorted := True;
    GSeenDesktopIds.CaseSensitive := True;
    GSeenDesktopIds.Duplicates := dupIgnore;
    try
      for I := 0 to High(AppDirs) do
        ScanDesktopFolder(AppDirs[I], Ini);
    finally
      FreeAndNil(GSeenDesktopIds);
    end;
  finally
    Ini.Free;
  end;

  if (ViewMode < 0) or (ViewMode > 2) then ViewMode := 0;

  if (MenuPosition < 0) or (MenuPosition > 2) then MenuPosition := 0;
  if (MenuHeightPct < 1) or (MenuHeightPct > 100) then MenuHeightPct := 100;
  if (MenuWidthPct < 1) or (MenuWidthPct > 100) then MenuWidthPct := 50;
  if (Transparency < 0) or (Transparency > 90) then Transparency := 0;

  // Buscador superior
  Edit1 := TEdit.Create(Self);
  Edit1.Parent := Self;
  Edit1.Align := alTop;
  Edit1.Color := $00333333;
  Edit1.Font.Color := clWhite;
  Edit1.Font.Size := 11;
  Edit1.BorderSpacing.Bottom := 6;
  Edit1.OnChange := @Edit1Change;
  Edit1.OnKeyDown := @Edit1KeyDown;

  // Barra de aplicaciones más usadas
  HoveredMostUsedPos := -1;
  RightClickedMostUsedAppIdx := -1;

  PanelMostUsed := TPanel.Create(Self);
  PanelMostUsed.Parent := Self;
  PanelMostUsed.Top := 100;
  PanelMostUsed.Align := alTop;
  PanelMostUsed.Height := 100;
  PanelMostUsed.BevelOuter := bvNone;
  PanelMostUsed.Color := AdjustShade(BgColor, 8);
  PanelMostUsed.BorderSpacing.Bottom := 6;
  PanelMostUsed.Visible := False;

  LblMostUsedTitle := TLabel.Create(PanelMostUsed);
  LblMostUsedTitle.Parent := PanelMostUsed;
  LblMostUsedTitle.Align := alTop;
  LblMostUsedTitle.Height := 16;
  LblMostUsedTitle.BorderSpacing.Left := 6;
  LblMostUsedTitle.BorderSpacing.Top := 4;
  LblMostUsedTitle.Font.Size := 8;
  LblMostUsedTitle.Font.Style := [fsBold];
  LblMostUsedTitle.Caption := 'Most Used';

  ScrollMostUsed := TScrollBox.Create(PanelMostUsed);
  ScrollMostUsed.Parent := PanelMostUsed;
  ScrollMostUsed.Align := alClient;
  ScrollMostUsed.BorderStyle := bsNone;
  ScrollMostUsed.Color := PanelMostUsed.Color;
  ScrollMostUsed.VertScrollBar.Visible := False;
  ScrollMostUsed.HorzScrollBar.Tracking := True;
  ScrollMostUsed.HorzScrollBar.Smooth := True;
  ScrollMostUsed.OnResize := @ScrollMostUsedResize;

  PaintBoxMostUsed := TPaintBox.Create(ScrollMostUsed);
  PaintBoxMostUsed.Parent := ScrollMostUsed;
  PaintBoxMostUsed.Align := alLeft;
  PaintBoxMostUsed.Width := 100;
  PaintBoxMostUsed.Cursor := crHandPoint;
  PaintBoxMostUsed.OnPaint := @PaintBoxMostUsedPaint;
  PaintBoxMostUsed.OnMouseMove := @PaintBoxMostUsedMouseMove;
  PaintBoxMostUsed.OnMouseLeave := @PaintBoxMostUsedMouseLeave;
  PaintBoxMostUsed.OnMouseDown := @PaintBoxMostUsedMouseDown;

  MostUsedPopupMenu := TPopupMenu.Create(Self);
  MenuItemRemoveMostUsed := TMenuItem.Create(MostUsedPopupMenu);
  MenuItemRemoveMostUsed.Caption := 'Remove from Most Used';
  MenuItemRemoveMostUsed.OnClick := @MenuItemRemoveMostUsedClick;
  MostUsedPopupMenu.Items.Add(MenuItemRemoveMostUsed);

  // Encabezado de navegación de carpetas
  PanelFolderHeader := TPanel.Create(Self);
  PanelFolderHeader.Parent := Self;
  PanelFolderHeader.Top := 220;
  PanelFolderHeader.Align := alTop;
  PanelFolderHeader.Height := 26;
  PanelFolderHeader.BevelOuter := bvNone;
  PanelFolderHeader.BorderSpacing.Bottom := 4;
  PanelFolderHeader.Visible := False;

  BtnFolderBack := TPanel.Create(PanelFolderHeader);
  BtnFolderBack.Parent := PanelFolderHeader;
  BtnFolderBack.Align := alLeft;
  BtnFolderBack.Width := 28;
  BtnFolderBack.BevelOuter := bvNone;
  BtnFolderBack.Caption := '←';
  BtnFolderBack.Font.Style := [fsBold];
  BtnFolderBack.Cursor := crHandPoint;
  BtnFolderBack.OnClick := @BtnFolderBackClick;

  LblFolderHeader := TLabel.Create(PanelFolderHeader);
  LblFolderHeader.Parent := PanelFolderHeader;
  LblFolderHeader.Align := alClient;
  LblFolderHeader.Alignment := taCenter;
  LblFolderHeader.Layout := tlCenter;
  LblFolderHeader.Font.Size := 9;
  LblFolderHeader.Font.Style := [fsBold];

  // Lista / Rejilla principal
  ListBox1 := TListBox.Create(Self);
  ListBox1.Parent := Self;
  ListBox1.Align := alClient;
  ListBox1.Color := $00222222;
  ListBox1.Font.Color := clWhite;
  ListBox1.Font.Size := 10;
  ListBox1.BorderStyle := bsNone;
  ListBox1.Style := lbOwnerDrawFixed;
  ListBox1.OnDrawItem := @ListBox1DrawItem;
  ListBox1.OnMouseDown := @ListBox1MouseDown;
  ListBox1.OnDblClick := @ListBox1DblClick;

  FolderState := fsNormal;
  ActiveFolderIdx := -1;
  RightClickedFolderIdx := -1;
  LoadFolders;
  ApplyViewMode(ViewMode);

  // Barra inferior de perfil y acciones
  PanelUser := TPanel.Create(Self);
  PanelUser.Parent := Self;
  PanelUser.Align := alBottom;
  PanelUser.Height := 52;
  PanelUser.BevelOuter := bvNone;
  PanelUser.Color := $002B2B2B;
  PanelUser.BorderSpacing.Top := 6;

  ImgAvatar := TImage.Create(PanelUser);
  ImgAvatar.Parent := PanelUser;
  ImgAvatar.Width := 36;
  ImgAvatar.Height := 36;
  ImgAvatar.Stretch := True;

  LblUser := TLabel.Create(PanelUser);
  LblUser.Parent := PanelUser;
  LblUser.Font.Color := clWhite;
  LblUser.Font.Size := 11;
  LblUser.Font.Style := [fsBold];

  if SavedUser <> '' then
    LblUser.Caption := SavedUser
  else
  begin
    LblUser.Caption := GetEnvironmentVariable('USER');
    if LblUser.Caption = '' then
      LblUser.Caption := 'User';
  end;

  BtnSettings := TPanel.Create(PanelUser);
  BtnSettings.Parent := PanelUser;
  BtnSettings.Width := 32;
  BtnSettings.Height := 32;
  BtnSettings.Left := 8;
  BtnSettings.Top := (PanelUser.Height - BtnSettings.Height) div 2;
  BtnSettings.BevelOuter := bvNone;
  BtnSettings.Color := $003A3A3A;
  BtnSettings.Font.Color := clWhite;
  BtnSettings.Font.Size := 12;
  BtnSettings.Caption := '⚙';
  BtnSettings.Cursor := crHandPoint;
  BtnSettings.OnClick := @BtnSettingsClick;

  BtnPower := TPanel.Create(PanelUser);
  BtnPower.Parent := PanelUser;
  BtnPower.Width := 32;
  BtnPower.Height := 32;
  BtnPower.Left := BtnSettings.Left + BtnSettings.Width + 6;
  BtnPower.Top := (PanelUser.Height - BtnPower.Height) div 2;
  BtnPower.BevelOuter := bvNone;
  BtnPower.Color := $003A3A3A;
  BtnPower.Caption := '';
  BtnPower.Cursor := crHandPoint;
  BtnPower.OnClick := @BtnPowerClick;
  BtnPower.OnPaint := @BtnPowerPaint;

  BtnFiles := TPanel.Create(PanelUser);
  BtnFiles.Parent := PanelUser;
  BtnFiles.Width := 32;
  BtnFiles.Height := 32;
  BtnFiles.Top := (PanelUser.Height - BtnFiles.Height) div 2;
  BtnFiles.BevelOuter := bvNone;
  BtnFiles.Color := $003A3A3A;
  BtnFiles.Font.Color := clWhite;
  BtnFiles.Font.Size := 12;
  BtnFiles.Caption := '⌂';
  BtnFiles.Cursor := crHandPoint;
  BtnFiles.OnClick := @BtnFilesClick;

  BtnFolders := TPanel.Create(PanelUser);
  BtnFolders.Parent := PanelUser;
  BtnFolders.Width := 32;
  BtnFolders.Height := 32;
  BtnFolders.Top := (PanelUser.Height - BtnFolders.Height) div 2;
  BtnFolders.BevelOuter := bvNone;
  BtnFolders.Color := $003A3A3A;
  BtnFolders.Font.Color := clWhite;
  BtnFolders.Font.Size := 12;
  BtnFolders.Caption := '▤';
  BtnFolders.Cursor := crHandPoint;
  BtnFolders.OnClick := @BtnFoldersClick;

  // Temporizadores y menús contextuales
  ApplyTheme;
  AlphaBlend := True;
  AlphaBlendValue := 15;
  LauncherFadeTimer := TTimer.Create(Self);
  LauncherFadeTimer.Interval := 16;
  LauncherFadeTimer.Enabled := False;
  LauncherFadeTimer.OnTimer := @LauncherFadeTimerTick;

  FocusTimer := TTimer.Create(Self);
  FocusTimer.Interval := 35;
  FocusTimer.Enabled := True;
  FocusTimer.OnTimer := @FocusTimerTick;

  AppPopupMenu := TPopupMenu.Create(Self);
  AppPopupMenu.OnPopup := @AppPopupMenuPopup;

  MenuItemChangeIcon := TMenuItem.Create(AppPopupMenu);
  MenuItemChangeIcon.Caption := 'Change Icon';
  MenuItemChangeIcon.OnClick := @MenuItemChangeIconClick;
  AppPopupMenu.Items.Add(MenuItemChangeIcon);

  MenuItemRestoreIcon := TMenuItem.Create(AppPopupMenu);
  MenuItemRestoreIcon.Caption := 'Restore Original Icon';
  MenuItemRestoreIcon.OnClick := @MenuItemRestoreIconClick;
  AppPopupMenu.Items.Add(MenuItemRestoreIcon);

  MenuItemRemoveFromFolder := TMenuItem.Create(AppPopupMenu);
  MenuItemRemoveFromFolder.Caption := 'Remove from Folder';
  MenuItemRemoveFromFolder.OnClick := @MenuItemRemoveFromFolderClick;
  AppPopupMenu.Items.Add(MenuItemRemoveFromFolder);

  FolderPopupMenu := TPopupMenu.Create(Self);

  MenuItemRenameFolder := TMenuItem.Create(FolderPopupMenu);
  MenuItemRenameFolder.Caption := 'Rename Folder';
  MenuItemRenameFolder.OnClick := @MenuItemRenameFolderClick;
  FolderPopupMenu.Items.Add(MenuItemRenameFolder);

  MenuItemFolderColor := TMenuItem.Create(FolderPopupMenu);
  MenuItemFolderColor.Caption := 'Change Color';
  MenuItemFolderColor.OnClick := @MenuItemFolderColorClick;
  FolderPopupMenu.Items.Add(MenuItemFolderColor);

  MenuItemDeleteFolder := TMenuItem.Create(FolderPopupMenu);
  MenuItemDeleteFolder.Caption := 'Delete Folder';
  MenuItemDeleteFolder.OnClick := @MenuItemDeleteFolderClick;
  FolderPopupMenu.Items.Add(MenuItemDeleteFolder);
end;

procedure TForm1.FormShow(Sender: TObject);
var
  AreaUtil, FullBounds: TRect;
  MargenVertical, MargenLateral, Space45Cm, MaxH, MinH, MaxW, MinW, WorkW: Integer;
begin
  if FullscreenMode then
  begin
    FullBounds := Screen.PrimaryMonitor.BoundsRect;
    WindowState := wsFullScreen;
    SetBounds(FullBounds.Left, FullBounds.Top,
      FullBounds.Right - FullBounds.Left, FullBounds.Bottom - FullBounds.Top);
  end
  else
  begin
    if WindowState <> wsNormal then
      WindowState := wsNormal;

    AreaUtil := Screen.PrimaryMonitor.WorkareaRect;
    WorkW := AreaUtil.Right - AreaUtil.Left;
    MargenVertical := Round((2.5 / 2.54) * Screen.PixelsPerInch);
    MargenLateral := Round((0.5 / 2.54) * Screen.PixelsPerInch);
    Space45Cm := Round((4.5 / 2.54) * Screen.PixelsPerInch);

    UpdateMostUsedPanel;
    MaxH := (AreaUtil.Bottom - AreaUtil.Top) - (MargenVertical * 2);
    MinH := (BorderWidth * 2) + Edit1.Height + Edit1.BorderSpacing.Bottom +
            ListBox1.ItemHeight + PanelUser.BorderSpacing.Top + PanelUser.Height;
    if PanelMostUsed.Visible then
      MinH := MinH + PanelMostUsed.Height + PanelMostUsed.BorderSpacing.Bottom;
    if MaxH < MinH then MaxH := MinH;

    Height := MinH + Round(((MaxH - MinH) * (MenuHeightPct - 1)) / 99);
    Top := AreaUtil.Top + (((AreaUtil.Bottom - AreaUtil.Top) - Height) div 2);

    MinW := (BorderWidth * 2) + 114;
    if MenuPosition = 1 then
      MaxW := WorkW - (Space45Cm * 2)
    else
      MaxW := WorkW - MargenLateral - Space45Cm;

    if MaxW < MinW then MaxW := MinW;
    Width := MinW + Round(((MaxW - MinW) * (MenuWidthPct - 1)) / 99);

    case MenuPosition of
      1: Left := AreaUtil.Left + ((WorkW - Width) div 2);
      2: Left := AreaUtil.Right - Width - MargenLateral;
    else
      Left := AreaUtil.Left + MargenLateral;
    end;
  end;

  if (FileBrowserForm = nil) or (not FileBrowserForm.Visible) then
    ListBox1.BorderSpacing.Right := 0;

  ApplyViewMode(ViewMode);
  CenterUserPanel;

  BtnFiles.Left := (Width - (BorderWidth * 2)) - BtnFiles.Width - 8;
  BtnFolders.Left := BtnFiles.Left - BtnFolders.Width - 6;
  if (FileBrowserForm <> nil) and FileBrowserForm.IsOpen then
    FileBrowserForm.UpdatePlacementAndTheme;

  if Transparency > 0 then
  begin
    AlphaBlend := True;
    AlphaBlendValue := 15;
    LauncherFadeTimer.Enabled := True;
  end
  else
  begin
    LauncherFadeTimer.Enabled := False;
    AlphaBlend := False;
  end;

  {$IFDEF LCLGTK2}
  HandleNeeded;
  gtk_window_set_type_hint(PGtkWindow(Handle), GDK_WINDOW_TYPE_HINT_UTILITY);
  gtk_window_set_skip_taskbar_hint(PGtkWindow(Handle), True);
  gtk_window_set_skip_pager_hint(PGtkWindow(Handle), True);
  if PGtkWidget(Handle)^.window <> nil then
  begin
    gdk_window_set_skip_taskbar_hint(PGtkWidget(Handle)^.window, True);
    gdk_window_set_skip_pager_hint(PGtkWidget(Handle)^.window, True);
  end;
  {$ENDIF}

  ShowTick := GetTickCount64;
  Edit1.SetFocus;
end;

{ Tema, avatar y control de foco }

procedure TForm1.CenterUserPanel;
var
  InnerPanelW, AvailCenterW, TextW, TotalProfileW: Integer;
begin
  InnerPanelW := Width - (BorderWidth * 2);
  AvailCenterW := InnerPanelW - 168;
  PanelUser.Canvas.Font.Assign(LblUser.Font);
  TextW := PanelUser.Canvas.TextWidth(LblUser.Caption);
  TotalProfileW := ImgAvatar.Width + 10 + TextW;

  if AvailCenterW >= TotalProfileW then
  begin
    ImgAvatar.Visible := True;
    LblUser.Visible := True;
    ImgAvatar.Left := (InnerPanelW - TotalProfileW) div 2;
    ImgAvatar.Top := (PanelUser.Height - ImgAvatar.Height) div 2;
    LblUser.Left := ImgAvatar.Left + ImgAvatar.Width + 10;
    LblUser.Top := (PanelUser.Height - PanelUser.Canvas.TextHeight(LblUser.Caption)) div 2;
  end
  else if AvailCenterW >= ImgAvatar.Width then
  begin
    ImgAvatar.Visible := True;
    LblUser.Visible := False;
    ImgAvatar.Left := (InnerPanelW - ImgAvatar.Width) div 2;
    ImgAvatar.Top := (PanelUser.Height - ImgAvatar.Height) div 2;
  end
  else
  begin
    ImgAvatar.Visible := False;
    LblUser.Visible := False;
  end;
end;

procedure TForm1.ApplyTheme;
begin
  Color := BgColor;
  ListBox1.Color := BgColor;
  Edit1.Color := AdjustShade(BgColor, 18);
  PanelUser.Color := AdjustShade(BgColor, 12);
  BtnSettings.Color := AdjustShade(BgColor, 26);
  BtnFiles.Color := AdjustShade(BgColor, 26);

  Edit1.Font.Color := TextColor;
  ListBox1.Font.Color := TextColor;
  LblUser.Font.Color := TextColor;
  BtnSettings.Font.Color := TextColor;
  BtnFiles.Font.Color := TextColor;

  PanelMostUsed.Color := AdjustShade(BgColor, 8);
  ScrollMostUsed.Color := PanelMostUsed.Color;
  LblMostUsedTitle.Font.Color := TextColor;

  PaintBoxMostUsed.Invalidate;
  LoadAvatar(CurrentAvatarPath);
  ListBox1.Invalidate;

  if FolderState = fsNormal then
    BtnFolders.Color := AdjustShade(BgColor, 26)
  else
    BtnFolders.Color := AdjustShade(BgColor, 52);
  BtnFolders.Font.Color := TextColor;

  PanelFolderHeader.Color := AdjustShade(BgColor, 12);
  BtnFolderBack.Color := AdjustShade(BgColor, 24);
  BtnFolderBack.Font.Color := TextColor;
  LblFolderHeader.Font.Color := TextColor;

  BtnPower.Color := AdjustShade(BgColor, 26);
  BtnPower.Invalidate;
end;

procedure TForm1.LoadAvatar(const ImgPath: string);
var
  Bmp: TBitmap;
  Pic: TPicture;
  X, Y, ScaledW, ScaledH: Integer;
  Dx, Dy, Ox, Oy, Mx, Dist, Alpha: Double;
  C, BgC: TColor;
  R, G, B, BgR, BgG, BgB: Byte;
begin
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(36, 36);
    Bmp.Canvas.Brush.Color := clWhite;
    Bmp.Canvas.FillRect(0, 0, 36, 36);

    if (ImgPath <> '') and FileExists(ImgPath) then
    begin
      Pic := TPicture.Create;
      try
        try
          Pic.LoadFromFile(ImgPath);
          if (Pic.Graphic <> nil) and (not Pic.Graphic.Empty) and (Pic.Width > 0) and (Pic.Height > 0) then
          begin
            if Pic.Width > Pic.Height then
            begin
              ScaledW := Round(36 * (Pic.Width / Pic.Height));
              Bmp.Canvas.StretchDraw(Rect((36 - ScaledW) div 2, 0, ((36 - ScaledW) div 2) + ScaledW, 36), Pic.Graphic);
            end
            else
            begin
              ScaledH := Round(36 * (Pic.Height / Pic.Width));
              Bmp.Canvas.StretchDraw(Rect(0, (36 - ScaledH) div 2, 36, ((36 - ScaledH) div 2) + ScaledH), Pic.Graphic);
            end;
          end;
        except
        end;
      finally
        Pic.Free;
      end;
    end;

    // Recorte redondeado con antialiasing
    BgC := ColorToRGB(PanelUser.Color);
    BgR := Red(BgC);
    BgG := Green(BgC);
    BgB := Blue(BgC);

    for Y := 0 to 35 do
      for X := 0 to 35 do
      begin
        Dx := Abs(X - 17.5) - 9.5;
        Dy := Abs(Y - 17.5) - 9.5;
        Ox := Dx; if Ox < 0 then Ox := 0;
        Oy := Dy; if Oy < 0 then Oy := 0;
        Mx := Dx; if Dy > Mx then Mx := Dy;
        if Mx > 0 then Mx := 0;
        Dist := Sqrt(Ox * Ox + Oy * Oy) + Mx - 8.0;

        if Dist > 0.5 then
          Bmp.Canvas.Pixels[X, Y] := PanelUser.Color
        else if Dist > -0.5 then
        begin
          Alpha := 0.5 - Dist;
          C := ColorToRGB(Bmp.Canvas.Pixels[X, Y]);
          R := Round(Red(C) * Alpha + BgR * (1.0 - Alpha));
          G := Round(Green(C) * Alpha + BgG * (1.0 - Alpha));
          B := Round(Blue(C) * Alpha + BgB * (1.0 - Alpha));
          Bmp.Canvas.Pixels[X, Y] := RGBToColor(R, G, B);
        end;
      end;

    ImgAvatar.Picture.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TForm1.FormDeactivate(Sender: TObject);
begin
  if IsOpeningSettings or (not Visible) then Exit;
  if (GetTickCount64 - ShowTick) < 450 then Exit;
  if (FileBrowserForm <> nil) and FileBrowserForm.Visible then Exit;
  HideLauncher;
end;

procedure TForm1.FocusTimerTick(Sender: TObject);
var
  ClickedOutside, InMain, InFiles, AppFocused: Boolean;
begin
  if QuitRequested then
  begin
    Application.Terminate;
    Exit;
  end;

  if WakeUpRequested then
  begin
    WakeUpRequested := False;
    ShowLauncher;
    Exit;
  end;

  if IsOpeningSettings or (not Visible) then Exit;
  if (GetTickCount64 - ShowTick) < 450 then Exit;

  InMain := PtInRect(BoundsRect, Mouse.CursorPos);
  InFiles := (FileBrowserForm <> nil) and FileBrowserForm.Visible and
             PtInRect(FileBrowserForm.BoundsRect, Mouse.CursorPos);

  ClickedOutside := ((GetKeyState(VK_LBUTTON) < 0) or (GetKeyState(VK_RBUTTON) < 0))
                    and (not InMain) and (not InFiles);

  AppFocused := Application.Active or (Screen.ActiveForm = Self) or
                ((FileBrowserForm <> nil) and (Screen.ActiveForm = FileBrowserForm));

  if (not AppFocused) or ClickedOutside then
    HideLauncher;
end;

function TForm1.GetTargetAlpha: Byte;
begin
  Result := Round(255 * (100 - Transparency) / 100);
end;

procedure TForm1.LauncherFadeTimerTick(Sender: TObject);
var
  TargetAlpha: Byte;
begin
  TargetAlpha := GetTargetAlpha;
  if AlphaBlendValue + 20 < TargetAlpha then
    AlphaBlendValue := AlphaBlendValue + 20
  else
  begin
    AlphaBlendValue := TargetAlpha;
    if Transparency = 0 then
      AlphaBlend := False;
    LauncherFadeTimer.Enabled := False;
  end;
end;

{ Escaneo de archivos .desktop e iconos }

procedure TForm1.ScanDesktopFolder(const Folder: string; Ini: TIniFile);
var
  RootDir: string;

  procedure ScanRec(const RelDir: string; Depth: Integer);
  var
    SR: TSearchRec;
    CurrDir, FullPath, DeskId, NextRel: string;
  begin
    if Depth > 3 then Exit;
    CurrDir := RootDir + RelDir;
    if not DirectoryExists(CurrDir) then Exit;

    if FindFirst(CurrDir + '*', faAnyFile, SR) = 0 then
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        FullPath := CurrDir + SR.Name;

        if (SR.Attr and faDirectory) <> 0 then
        begin
          if RelDir = '' then
            NextRel := SR.Name + '/'
          else
            NextRel := RelDir + SR.Name + '/';
          ScanRec(NextRel, Depth + 1);
        end
        else if (LowerCase(ExtractFileExt(SR.Name)) = '.desktop') and
                IsRegularOrLinkFile(FullPath) then
        begin
          if RelDir = '' then
            DeskId := SR.Name
          else
            DeskId := StringReplace(RelDir, '/', '-', [rfReplaceAll]) + SR.Name;

          if GSeenDesktopIds <> nil then
          begin
            if GSeenDesktopIds.IndexOf(DeskId) >= 0 then Continue;
            GSeenDesktopIds.Add(DeskId);
          end;

          ParseDesktopFile(FullPath, Ini);
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

begin
  RootDir := IncludeTrailingPathDelimiter(Folder);
  if not DirectoryExists(RootDir) then Exit;
  ScanRec('', 0);
end;

procedure TForm1.ParseDesktopFile(const FilePath: string; Ini: TIniFile);
var
  SL: TStringList;
  I, EqPos, N, NamePriority: Integer;
  Line, Section, Key, Val: string;
  AppName, AppExec, AppIcon, AppType, CustomIconPath, AppKey: string;
  NoDisp: Boolean;
begin
  if not IsRegularOrLinkFile(FilePath) then Exit;
  InitUserLocale;

  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(FilePath);
    except
      Exit;
    end;

    Section := '';
    AppName := '';
    NamePriority := 0;
    AppExec := '';
    AppIcon := '';
    AppType := '';
    NoDisp := False;

    for I := 0 to SL.Count - 1 do
    begin
      Line := Trim(SL[I]);
      if (Line = '') or (Line[1] = '#') then Continue;

      if (Line[1] = '[') and (Line[Length(Line)] = ']') then
      begin
        Section := Line;
        Continue;
      end;

      if Section <> '[Desktop Entry]' then Continue;

      EqPos := Pos('=', Line);
      if EqPos = 0 then Continue;

      Key := Trim(Copy(Line, 1, EqPos - 1));
      Val := Trim(Copy(Line, EqPos + 1, MaxInt));

      if (Key = 'Name') and (NamePriority < 1) then
      begin
        AppName := Val;
        NamePriority := 1;
      end
      else if (GUserLocaleLang <> '') and (Key = 'Name[' + GUserLocaleLang + ']') and
              (NamePriority < 2) then
      begin
        AppName := Val;
        NamePriority := 2;
      end
      else if (GUserLocaleFull <> '') and (Key = 'Name[' + GUserLocaleFull + ']') and
              (NamePriority < 3) then
      begin
        AppName := Val;
        NamePriority := 3;
      end
      else if Key = 'Type' then AppType := LowerCase(Val)
      else if Key = 'Exec' then AppExec := Val
      else if Key = 'Icon' then AppIcon := Val
      else if (Key = 'NoDisplay') and (LowerCase(Val) = 'true') then NoDisp := True
      else if (Key = 'Hidden') and (LowerCase(Val) = 'true') then NoDisp := True;
    end;

    if (AppType <> '') and (AppType <> 'application') then Exit;

    if (not NoDisp) and (AppName <> '') and (AppExec <> '') then
    begin
      N := Length(AllApps);
      SetLength(AllApps, N + 1);
      AllApps[N].Name := AppName;
      AllApps[N].ExecCmd := CleanExec(AppExec);
      AllApps[N].DefaultIconName := AppIcon;
      AllApps[N].Icon := nil;
      AllApps[N].IconLoaded := False;

      AppKey := MakeAppKey(AppName, AllApps[N].ExecCmd);
      CustomIconPath := Ini.ReadString('CustomIcons', AppKey, '');
      AllApps[N].LaunchCount := Ini.ReadInteger('MostUsed', AppKey, 0);

      if (CustomIconPath <> '') and IsRegularOrLinkFile(CustomIconPath) then
        AllApps[N].IconName := CustomIconPath
      else
        AllApps[N].IconName := AppIcon;
    end;
  finally
    SL.Free;
  end;
end;


procedure TForm1.EnsureAppIcon(AppIdx: Integer);
begin
  if (AppIdx < 0) or (AppIdx > High(AllApps)) then Exit;
  if AllApps[AppIdx].IconLoaded then Exit;
  AllApps[AppIdx].IconLoaded := True;
  AllApps[AppIdx].Icon := LoadAppIcon(AllApps[AppIdx].IconName);
end;

{$IFDEF LCLGTK2}
function PixbufToGraphic(Pixbuf: PGdkPixbuf): TGraphic;
var
  W, H, OutW, OutH, Channels, RowStride: Integer;
  X, Y, SX, SY, X0, X1, Y0, Y1, Cnt: Integer;
  Pixels, RowPtr, P: PByte;
  R, G, B, A: Word;
  PR, PG, PB, PA, SumR, SumG, SumB, SumA: Int64;
  HasAlpha: Boolean;
  IntfImg: TLazIntfImage;
  Col: TFPColor;
  Png: TPortableNetworkGraphic;
begin
  Result := nil;
  if Pixbuf = nil then Exit;

  W := gdk_pixbuf_get_width(Pixbuf);
  H := gdk_pixbuf_get_height(Pixbuf);
  if (W <= 0) or (H <= 0) then Exit;

  Channels := gdk_pixbuf_get_n_channels(Pixbuf);
  if Channels < 3 then Exit;

  RowStride := gdk_pixbuf_get_rowstride(Pixbuf);
  Pixels := PByte(gdk_pixbuf_get_pixels(Pixbuf));
  if Pixels = nil then Exit;

  HasAlpha := gdk_pixbuf_get_has_alpha(Pixbuf) and (Channels >= 4);

  if (W > 96) or (H > 96) then
  begin
    if W >= H then
    begin
      OutW := 64;
      OutH := Round(64 * (H / W));
    end
    else
    begin
      OutH := 64;
      OutW := Round(64 * (W / H));
    end;
    if OutW < 1 then OutW := 1;
    if OutH < 1 then OutH := 1;
  end
  else
  begin
    OutW := W;
    OutH := H;
  end;

  IntfImg := TLazIntfImage.Create(0, 0, [riqfRGB, riqfAlpha]);
  try
    IntfImg.SetSize(OutW, OutH);
    if (OutW = W) and (OutH = H) then
    begin
      for Y := 0 to H - 1 do
      begin
        RowPtr := Pixels;
        Inc(RowPtr, Y * RowStride);
        for X := 0 to W - 1 do
        begin
          P := RowPtr;
          Inc(P, X * Channels);
          R := P^; Inc(P);
          G := P^; Inc(P);
          B := P^;
          if HasAlpha then begin Inc(P); A := P^; end else A := 255;

          Col.Red := R or (R shl 8);
          Col.Green := G or (G shl 8);
          Col.Blue := B or (B shl 8);
          Col.Alpha := A or (A shl 8);
          IntfImg.Colors[X, Y] := Col;
        end;
      end;
    end
    else
    begin
      for Y := 0 to OutH - 1 do
      begin
        Y0 := (Y * H) div OutH;
        Y1 := ((Y + 1) * H) div OutH;
        if Y1 <= Y0 then Y1 := Y0 + 1;
        if Y1 > H then Y1 := H;

        for X := 0 to OutW - 1 do
        begin
          X0 := (X * W) div OutW;
          X1 := ((X + 1) * W) div OutW;
          if X1 <= X0 then X1 := X0 + 1;
          if X1 > W then X1 := W;

          SumR := 0; SumG := 0; SumB := 0; SumA := 0; Cnt := 0;
          for SY := Y0 to Y1 - 1 do
          begin
            RowPtr := Pixels;
            Inc(RowPtr, SY * RowStride);
            for SX := X0 to X1 - 1 do
            begin
              P := RowPtr;
              Inc(P, SX * Channels);
              PR := P^; Inc(P);
              PG := P^; Inc(P);
              PB := P^;
              if HasAlpha then begin Inc(P); PA := P^; end else PA := 255;
              Inc(SumA, PA);
              Inc(SumR, PR * PA);
              Inc(SumG, PG * PA);
              Inc(SumB, PB * PA);
              Inc(Cnt);
            end;
          end;

          if (Cnt > 0) and (SumA > 0) then
          begin
            A := Word(SumA div Cnt);
            R := Word(SumR div SumA);
            G := Word(SumG div SumA);
            B := Word(SumB div SumA);
          end
          else
          begin
            A := 0; R := 0; G := 0; B := 0;
          end;

          Col.Red := R or (R shl 8);
          Col.Green := G or (G shl 8);
          Col.Blue := B or (B shl 8);
          Col.Alpha := A or (A shl 8);
          IntfImg.Colors[X, Y] := Col;
        end;
      end;
    end;

    Png := TPortableNetworkGraphic.Create;
    Png.PixelFormat := pf32bit;
    Png.LoadFromIntfImage(IntfImg);
    Result := Png;
  finally
    IntfImg.Free;
  end;
end;
{$ENDIF}

function LoadImageFile(const FilePath: string): TGraphic;
var
  Pic: TPicture;
  LowPath, Ext: string;
  PreferPixbuf: Boolean;
  {$IFDEF LCLGTK2}
  Pixbuf: PGdkPixbuf;
  Err: PGError;
  {$ENDIF}
begin
  Result := nil;
  if not IsRegularOrLinkFile(FilePath) then Exit;

  LowPath := LowerCase(FilePath);
  Ext := ExtractFileExt(LowPath);
  PreferPixbuf := (Ext = '.svg') or (Ext = '.svgz') or
                  ((Length(LowPath) > 7) and (Copy(LowPath, Length(LowPath) - 6, 7) = '.svg.gz')) or
                  (Ext = '.webp') or (Ext = '.avif') or (Ext = '.heic') or (Ext = '.heif') or
                  (Ext = '.icns') or (Ext = '.gif') or (Ext = '.xbm') or (Ext = '.tga');

  {$IFDEF LCLGTK2}
  if PreferPixbuf then
  begin
    Err := nil;
    Pixbuf := gdk_pixbuf_new_from_file(PChar(FilePath), @Err);
    if Err <> nil then g_error_free(Err);
    if Pixbuf <> nil then
    try
      Result := PixbufToGraphic(Pixbuf);
    finally
      g_object_unref(Pixbuf);
    end;
    Exit;
  end;
  {$ENDIF}

  Pic := TPicture.Create;
  try
    try
      Pic.LoadFromFile(FilePath);
      if (Pic.Graphic <> nil) and (not Pic.Graphic.Empty) then
      begin
        Result := TGraphic(Pic.Graphic.ClassType.Create);
        Result.Assign(Pic.Graphic);
      end;
    except
      Result := nil;
    end;
  finally
    Pic.Free;
  end;

  // Respaldo con gdk-pixbuf si TPicture falla (PNG/XPM/ICO raros o formatos extra)
  {$IFDEF LCLGTK2}
  if Result = nil then
  begin
    Err := nil;
    Pixbuf := gdk_pixbuf_new_from_file(PChar(FilePath), @Err);
    if Err <> nil then g_error_free(Err);
    if Pixbuf <> nil then
    try
      Result := PixbufToGraphic(Pixbuf);
    finally
      g_object_unref(Pixbuf);
    end;
  end;
  {$ENDIF}
end;

function TForm1.LoadAppIcon(const IconName: string): TGraphic;
var
  CleanName, BareName, CacheDir, CachePath, ResolvedPath, CacheKey: string;
  {$IFDEF LCLGTK2}
  Theme: PGtkIconTheme;
  Pixbuf: PGdkPixbuf;
  Err: PGError;
  {$ENDIF}
begin
  Result := nil;
  CleanName := StripQuotes(IconName);
  if CleanName = '' then Exit;

  // 1) Ruta directa (por ejemplo, icono personalizado)
  if IsRegularOrLinkFile(CleanName) then
  begin
    Result := LoadImageFile(CleanName);
    Exit;
  end;

  InitIconSystem;
  BareName := StripKnownIconExt(CleanName);

  CacheDir := GetConfigDir + 'icon_cache/' + GActiveThemeKey + '/';
  ForceDirectories(CacheDir);
  CachePath := CacheDir + MakeCacheFileName(BareName) + '.png';

  // 2) Caché en disco separada por tema
  if IsRegularOrLinkFile(CachePath) then
  begin
    Result := LoadImageFile(CachePath);
    if Result <> nil then Exit;
  end;

  // 3) Caché en memoria (evita reescanear si ocultas y vuelves a abrir Scralia)
  if GIconPathCache <> nil then
  begin
    CacheKey := GIconPathCache.Values[BareName];
    if CacheKey = '__MISS__' then Exit;
    if (CacheKey <> '') and IsRegularOrLinkFile(CacheKey) then
    begin
      Result := LoadImageFile(CacheKey);
      if Result <> nil then
      begin
        try
          if Result is TPortableNetworkGraphic then
            Result.SaveToFile(CachePath);
        except
        end;
        Exit;
      end;
    end;
  end;

  // 4) Tema nativo de iconos de GTK2 (usa XSettings en tiempo real)
  {$IFDEF LCLGTK2}
  Theme := gtk_icon_theme_get_default();
  if Theme <> nil then
  begin
    Err := nil;
    Pixbuf := gtk_icon_theme_load_icon(Theme, PChar(BareName), 48,
      GTK_ICON_LOOKUP_USE_BUILTIN, @Err);
    if Err <> nil then g_error_free(Err);
    if Pixbuf <> nil then
    try
      Result := PixbufToGraphic(Pixbuf);
      if Result <> nil then
      begin
        try
          if Result is TPortableNetworkGraphic then
            Result.SaveToFile(CachePath);
        except
        end;
        Exit;
      end;
    finally
      g_object_unref(Pixbuf);
    end;
  end;
  {$ENDIF}

  // 5) Resolución completa Freedesktop en Pascal puro (index.theme + herencia + Flatpak + pixmaps)
  ResolvedPath := ResolveFreedesktopIcon(BareName, 48);
  if ResolvedPath <> '' then
  begin
    if GIconPathCache <> nil then
      GIconPathCache.Values[BareName] := ResolvedPath;
    Result := LoadImageFile(ResolvedPath);
    if Result <> nil then
    begin
      try
        if Result is TPortableNetworkGraphic then
          Result.SaveToFile(CachePath);
      except
      end;
    end;
  end
  else if GIconPathCache <> nil then
    GIconPathCache.Values[BareName] := '__MISS__';
end;




function TForm1.CleanExec(const RawExec: string): string;
const
  Codes: array[0..11] of string = ('@@u', '@@', '%f', '%F', '%u', '%U', '%d', '%D', '%i', '%c', '%k', '%v');
var
  I: Integer;
begin
  Result := StringReplace(RawExec, '%%', #1, [rfReplaceAll]);
  for I := Low(Codes) to High(Codes) do
    Result := StringReplace(Result, Codes[I], '', [rfReplaceAll]);
  Result := StringReplace(Result, #1, '%', [rfReplaceAll]);
  Result := Trim(Result);
end;


{ Sección "Most Used" }

procedure TForm1.ScrollMostUsedResize(Sender: TObject);
var
  NeededW: Integer;
begin
  NeededW := Length(MostUsedIdx) * 84;
  if NeededW < ScrollMostUsed.ClientWidth then
    PaintBoxMostUsed.Width := ScrollMostUsed.ClientWidth
  else
    PaintBoxMostUsed.Width := NeededW;
  PaintBoxMostUsed.Invalidate;
end;

procedure TForm1.UpdateMostUsedPanel;
var
  I, J, TempIdx, NeededW: Integer;
  Key, SeenKeys: string;
  WasVisible: Boolean;
begin
  WasVisible := PanelMostUsed.Visible;
  HoveredMostUsedPos := -1;
  SetLength(MostUsedIdx, 0);

  if (not ShowMostUsed) or (Trim(Edit1.Text) <> '') then
  begin
    PanelMostUsed.Visible := False;
    Exit;
  end;

  SeenKeys := '|';
  for I := 0 to High(AllApps) do
  begin
    if AllApps[I].LaunchCount > 0 then
    begin
      Key := MakeAppKey(AllApps[I].Name, AllApps[I].ExecCmd);
      if Pos('|' + Key + '|', SeenKeys) = 0 then
      begin
        SeenKeys := SeenKeys + Key + '|';
        SetLength(MostUsedIdx, Length(MostUsedIdx) + 1);
        MostUsedIdx[High(MostUsedIdx)] := I;
      end;
    end;
  end;

  for I := 0 to High(MostUsedIdx) - 1 do
    for J := I + 1 to High(MostUsedIdx) do
      if AllApps[MostUsedIdx[J]].LaunchCount > AllApps[MostUsedIdx[I]].LaunchCount then
      begin
        TempIdx := MostUsedIdx[I];
        MostUsedIdx[I] := MostUsedIdx[J];
        MostUsedIdx[J] := TempIdx;
      end;

  if Length(MostUsedIdx) > 10 then
    SetLength(MostUsedIdx, 10);

  PanelMostUsed.Visible := (Length(MostUsedIdx) > 0);
  if PanelMostUsed.Visible then
  begin
    NeededW := Length(MostUsedIdx) * 84;
    if NeededW < ScrollMostUsed.ClientWidth then
      PaintBoxMostUsed.Width := ScrollMostUsed.ClientWidth
    else
      PaintBoxMostUsed.Width := NeededW;
    PaintBoxMostUsed.Invalidate;
  end;

  if WasVisible <> PanelMostUsed.Visible then
    ListBox1.Invalidate;
end;

function TForm1.GetMostUsedColAt(X: Integer): Integer;
var
  AvailW, ColW, DrawCount, StartX: Integer;
begin
  Result := -1;
  DrawCount := Length(MostUsedIdx);
  if DrawCount = 0 then Exit;

  AvailW := PaintBoxMostUsed.ClientWidth;
  ColW := 84;
  StartX := (AvailW - (DrawCount * ColW)) div 2;

  if (X >= StartX) and (X < StartX + DrawCount * ColW) then
    Result := (X - StartX) div ColW;
end;

procedure TForm1.PaintBoxMostUsedPaint(Sender: TObject);
var
  AvailW, AvailH, ColW, DrawCount, StartX, Col: Integer;
  IconX, IconY, TextX, TextY: Integer;
  CellRect: TRect;
  App: TAppEntry;
  LabelTxt, InitialChar: string;
  C: TCanvas;
begin
  C := PaintBoxMostUsed.Canvas;
  AvailW := PaintBoxMostUsed.ClientWidth;
  AvailH := PaintBoxMostUsed.ClientHeight;

  C.Brush.Color := PanelMostUsed.Color;
  C.FillRect(0, 0, AvailW, AvailH);

  DrawCount := Length(MostUsedIdx);
  if DrawCount = 0 then Exit;

  ColW := 84;
  StartX := (AvailW - (DrawCount * ColW)) div 2;

  for Col := 0 to DrawCount - 1 do
  begin
    EnsureAppIcon(MostUsedIdx[Col]);
    App := AllApps[MostUsedIdx[Col]];
    CellRect := Rect(
      StartX + Col * ColW + 2,
      2,
      StartX + (Col + 1) * ColW - 2,
      AvailH - 4
    );

    if Col = HoveredMostUsedPos then
    begin
      C.Brush.Color := AdjustShade(BgColor, 35);
      C.FillRect(CellRect);
    end;

    IconX := CellRect.Left + ((CellRect.Right - CellRect.Left - 32) div 2);
    IconY := CellRect.Top + 6;
    if App.Icon <> nil then
      C.StretchDraw(Rect(IconX, IconY, IconX + 32, IconY + 32), App.Icon)
    else
    begin
      C.Brush.Color := AdjustShade(BgColor, 25);
      C.FillRect(Rect(IconX, IconY, IconX + 32, IconY + 32));
      C.Brush.Style := bsClear;
      C.Font.Size := 11;
      C.Font.Color := TextColor;
      InitialChar := UpperCase(Copy(App.Name, 1, 1));
      TextX := IconX + ((32 - C.TextWidth(InitialChar)) div 2);
      TextY := IconY + ((32 - C.TextHeight(InitialChar)) div 2);
      C.TextOut(TextX, TextY, InitialChar);
    end;

    C.Brush.Style := bsClear;
    C.Font.Size := 8;
    C.Font.Color := TextColor;
    LabelTxt := FitTextToWidth(C, App.Name, (CellRect.Right - CellRect.Left) - 6);
    TextX := CellRect.Left + ((CellRect.Right - CellRect.Left - C.TextWidth(LabelTxt)) div 2);
    TextY := IconY + 35;
    C.TextOut(TextX, TextY, LabelTxt);
  end;
end;

procedure TForm1.PaintBoxMostUsedMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  NewHover: Integer;
begin
  NewHover := GetMostUsedColAt(X);
  if NewHover <> HoveredMostUsedPos then
  begin
    HoveredMostUsedPos := NewHover;
    PaintBoxMostUsed.Invalidate;
  end;
end;

procedure TForm1.PaintBoxMostUsedMouseLeave(Sender: TObject);
begin
  if HoveredMostUsedPos <> -1 then
  begin
    HoveredMostUsedPos := -1;
    PaintBoxMostUsed.Invalidate;
  end;
end;

procedure TForm1.PaintBoxMostUsedMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Col: Integer;
begin
  Col := GetMostUsedColAt(X);
  if (Col < 0) or (Col > High(MostUsedIdx)) then Exit;

  if Button = mbLeft then
    LaunchAppByIndex(MostUsedIdx[Col])
  else if Button = mbRight then
  begin
    RightClickedMostUsedAppIdx := MostUsedIdx[Col];
    MostUsedPopupMenu.PopUp;
  end;
end;

procedure TForm1.MenuItemRemoveMostUsedClick(Sender: TObject);
var
  TargetKey: string;
  I: Integer;
  Ini: TIniFile;
begin
  if (RightClickedMostUsedAppIdx < 0) or (RightClickedMostUsedAppIdx > High(AllApps)) then Exit;

  TargetKey := MakeAppKey(AllApps[RightClickedMostUsedAppIdx].Name, AllApps[RightClickedMostUsedAppIdx].ExecCmd);

  for I := 0 to High(AllApps) do
    if MakeAppKey(AllApps[I].Name, AllApps[I].ExecCmd) = TargetKey then
      AllApps[I].LaunchCount := 0;

  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.DeleteKey('MostUsed', TargetKey);
  finally
    Ini.Free;
  end;

  RightClickedMostUsedAppIdx := -1;
  UpdateMostUsedPanel;
end;

procedure TForm1.LaunchAppByIndex(AppIdx: Integer);
var
  Proc: TProcess;
  Ini: TIniFile;
begin
  if (AppIdx < 0) or (AppIdx > High(AllApps)) then Exit;

  Inc(AllApps[AppIdx].LaunchCount);
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteInteger('MostUsed',
      MakeAppKey(AllApps[AppIdx].Name, AllApps[AppIdx].ExecCmd),
      AllApps[AppIdx].LaunchCount);
  finally
    Ini.Free;
  end;

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := '/bin/sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('nohup ' + AllApps[AppIdx].ExecCmd + ' >/dev/null 2>&1 &');
    Proc.Options := [poDetached];
    Proc.Execute;
  finally
    Proc.Free;
  end;

  Sleep(120);
  HideLauncher;
end;

{ Gestión de carpetas y modos de vista }

procedure TForm1.Edit1Change(Sender: TObject);
begin
  FilterApps(Edit1.Text);
end;

function TForm1.GetEffectiveViewMode: Integer;
begin
  case FolderState of
    fsFolderPickApp: Result := 0;
    fsFoldersRoot,
    fsFolderContent: Result := 2;
  else
    Result := ViewMode;
  end;
end;

procedure TForm1.ApplyViewMode(NewMode: Integer);
begin
  ViewMode := NewMode;
  case GetEffectiveViewMode of
    0: ListBox1.ItemHeight := 36;
    1: ListBox1.ItemHeight := 62;
    2: ListBox1.ItemHeight := 78;
  end;
  FilterApps(Edit1.Text);
end;

procedure TForm1.SetFolderState(NewState: TFolderViewState; FolderIdx: Integer = -1);
begin
  FolderState := NewState;
  ActiveFolderIdx := FolderIdx;

  case FolderState of
    fsNormal:
      PanelFolderHeader.Visible := False;
    fsFoldersRoot:
      begin
        PanelFolderHeader.Visible := True;
        LblFolderHeader.Caption := 'Folders';
      end;
    fsFolderContent:
      begin
        PanelFolderHeader.Visible := True;
        if (ActiveFolderIdx >= 0) and (ActiveFolderIdx <= High(Folders)) then
          LblFolderHeader.Caption := Folders[ActiveFolderIdx].Name
        else
          LblFolderHeader.Caption := 'Folder';
      end;
    fsFolderPickApp:
      begin
        PanelFolderHeader.Visible := True;
        if (ActiveFolderIdx >= 0) and (ActiveFolderIdx <= High(Folders)) then
          LblFolderHeader.Caption := 'Add App to "' + Folders[ActiveFolderIdx].Name + '"'
        else
          LblFolderHeader.Caption := 'Select App';
      end;
  end;

  if FolderState = fsNormal then
    BtnFolders.Color := AdjustShade(BgColor, 26)
  else
    BtnFolders.Color := AdjustShade(BgColor, 52);

  ApplyViewMode(ViewMode);
end;

procedure TForm1.BtnFoldersClick(Sender: TObject);
begin
  Edit1.Text := '';
  if FolderState = fsNormal then
    SetFolderState(fsFoldersRoot, -1)
  else
    SetFolderState(fsNormal, -1);
  Edit1.SetFocus;
end;

procedure TForm1.BtnFolderBackClick(Sender: TObject);
begin
  Edit1.Text := '';
  case FolderState of
    fsFolderPickApp: SetFolderState(fsFolderContent, ActiveFolderIdx);
    fsFolderContent: SetFolderState(fsFoldersRoot, -1);
    fsFoldersRoot:   SetFolderState(fsNormal, -1);
  end;
  Edit1.SetFocus;
end;

procedure TForm1.LoadFolders;
var
  Ini: TIniFile;
  Cnt, I, P: Integer;
  AppsStr, Token: string;
begin
  SetLength(Folders, 0);
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Cnt := Ini.ReadInteger('Folders', 'Count', 0);
    if Cnt < 0 then Cnt := 0;
    SetLength(Folders, Cnt);
    for I := 0 to Cnt - 1 do
    begin
      Folders[I].Name := Ini.ReadString('Folders', 'Name_' + IntToStr(I), 'Folder ' + IntToStr(I + 1));
      Folders[I].Color := TColor(Ini.ReadInteger('Folders', 'Color_' + IntToStr(I), $008A5A2B));
      SetLength(Folders[I].AppKeys, 0);
      AppsStr := Ini.ReadString('Folders', 'Apps_' + IntToStr(I), '');
      while AppsStr <> '' do
      begin
        P := Pos('|', AppsStr);
        if P > 0 then
        begin
          Token := Copy(AppsStr, 1, P - 1);
          Delete(AppsStr, 1, P);
        end
        else
        begin
          Token := AppsStr;
          AppsStr := '';
        end;
        if Token <> '' then
        begin
          SetLength(Folders[I].AppKeys, Length(Folders[I].AppKeys) + 1);
          Folders[I].AppKeys[High(Folders[I].AppKeys)] := Token;
        end;
      end;
    end;
  finally
    Ini.Free;
  end;
end;

procedure TForm1.SaveFolders;
var
  Ini: TIniFile;
  I, J: Integer;
  AppsStr: string;
begin
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.EraseSection('Folders');
    Ini.WriteInteger('Folders', 'Count', Length(Folders));
    for I := 0 to High(Folders) do
    begin
      Ini.WriteString('Folders', 'Name_' + IntToStr(I), Folders[I].Name);
      Ini.WriteInteger('Folders', 'Color_' + IntToStr(I), Integer(Folders[I].Color));
      AppsStr := '';
      for J := 0 to High(Folders[I].AppKeys) do
        AppsStr := AppsStr + Folders[I].AppKeys[J] + '|';
      Ini.WriteString('Folders', 'Apps_' + IntToStr(I), AppsStr);
    end;
  finally
    Ini.Free;
  end;
end;

function TForm1.FindAppIndexByKey(const Key: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(AllApps) do
    if MakeAppKey(AllApps[I].Name, AllApps[I].ExecCmd) = Key then
    begin
      Result := I;
      Exit;
    end;
end;

function TForm1.FolderHasApp(FolderIdx: Integer; const AppKey: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  if (FolderIdx < 0) or (FolderIdx > High(Folders)) then Exit;
  for I := 0 to High(Folders[FolderIdx].AppKeys) do
    if Folders[FolderIdx].AppKeys[I] = AppKey then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TForm1.CreateNewFolder;
var
  FolderName: string;
  N: Integer;
begin
  IsOpeningSettings := True;
  try
    FolderName := '';
    if InputQuery('New Folder', 'Folder name:', FolderName) then
    begin
      FolderName := Trim(FolderName);
      if FolderName <> '' then
      begin
        N := Length(Folders);
        SetLength(Folders, N + 1);
        Folders[N].Name := FolderName;
        Folders[N].Color := $008A5A2B;
        SetLength(Folders[N].AppKeys, 0);
        SaveFolders;
        FilterApps(Edit1.Text);
      end;
    end;
  finally
    IsOpeningSettings := False;
    ShowTick := GetTickCount64;
    Edit1.SetFocus;
  end;
end;

procedure TForm1.OpenFolder(FolderIdx: Integer);
begin
  if (FolderIdx < 0) or (FolderIdx > High(Folders)) then Exit;
  Edit1.Text := '';
  SetFolderState(fsFolderContent, FolderIdx);
  Edit1.SetFocus;
end;

procedure TForm1.EnterPickAppMode;
begin
  if (ActiveFolderIdx < 0) or (ActiveFolderIdx > High(Folders)) then Exit;
  Edit1.Text := '';
  SetFolderState(fsFolderPickApp, ActiveFolderIdx);
  Edit1.SetFocus;
end;

procedure TForm1.AddAppToActiveFolder(AppIdx: Integer);
var
  Key: string;
  N: Integer;
begin
  if (ActiveFolderIdx < 0) or (ActiveFolderIdx > High(Folders)) then Exit;
  if (AppIdx < 0) or (AppIdx > High(AllApps)) then Exit;

  Key := MakeAppKey(AllApps[AppIdx].Name, AllApps[AppIdx].ExecCmd);
  if not FolderHasApp(ActiveFolderIdx, Key) then
  begin
    N := Length(Folders[ActiveFolderIdx].AppKeys);
    SetLength(Folders[ActiveFolderIdx].AppKeys, N + 1);
    Folders[ActiveFolderIdx].AppKeys[N] := Key;
    SaveFolders;
  end;

  Edit1.Text := '';
  SetFolderState(fsFolderContent, ActiveFolderIdx);
  Edit1.SetFocus;
end;

{ Filtrado, navegación y renderizado de lista/rejilla }

function TForm1.GetColumnCount: Integer;
var
  InnerW, EffMode: Integer;
begin
  InnerW := Width - (BorderWidth * 2) - 18;
  if (FileBrowserForm <> nil) and FileBrowserForm.IsOpen and FullscreenMode then
    InnerW := InnerW - (FileBrowserForm.BrowserContainer.Width + FileBrowserForm.BrowserContainer.BorderSpacing.Left);
  if InnerW < 60 then InnerW := 60;

  EffMode := GetEffectiveViewMode;
  case EffMode of
    0: Result := InnerW div 210;
    1: Result := InnerW div 74;
    2: Result := InnerW div 84;
  else
    Result := 1;
  end;

  if Result < 1 then Result := 1;
end;

procedure TForm1.FilterApps(const Query: string);
var
  I, AppIdx, Count, Cols, RowCount, R: Integer;
  Q: string;

  procedure AddDisplayItem(AKind: TDisplayItemKind; AIndex: Integer);
  begin
    if Count >= Length(DisplayItems) then
      SetLength(DisplayItems, Count + 32);
    DisplayItems[Count].Kind := AKind;
    DisplayItems[Count].Index := AIndex;
    Inc(Count);
  end;

begin
  Q := LowerCase(Trim(Query));
  ListBox1.Items.BeginUpdate;
  try
    ListBox1.Clear;
    SetLength(DisplayItems, 0);
    Count := 0;

    if FolderState = fsFolderPickApp then
    begin
      for I := 0 to High(AllApps) do
        if (Q = '') or (Pos(Q, LowerCase(AllApps[I].Name)) > 0) then
          AddDisplayItem(diApp, I);
    end
    else if Q <> '' then
    begin
      for I := 0 to High(Folders) do
        if Pos(Q, LowerCase(Folders[I].Name)) > 0 then
          AddDisplayItem(diFolder, I);

      for I := 0 to High(AllApps) do
        if Pos(Q, LowerCase(AllApps[I].Name)) > 0 then
          AddDisplayItem(diApp, I);
    end
    else
    begin
      case FolderState of
        fsNormal:
          for I := 0 to High(AllApps) do
            AddDisplayItem(diApp, I);

        fsFoldersRoot:
          begin
            AddDisplayItem(diAddFolder, -1);
            for I := 0 to High(Folders) do
              AddDisplayItem(diFolder, I);
          end;

        fsFolderContent:
          begin
            AddDisplayItem(diAddAppToFolder, -1);
            if (ActiveFolderIdx >= 0) and (ActiveFolderIdx <= High(Folders)) then
              for I := 0 to High(Folders[ActiveFolderIdx].AppKeys) do
              begin
                AppIdx := FindAppIndexByKey(Folders[ActiveFolderIdx].AppKeys[I]);
                if AppIdx >= 0 then
                  AddDisplayItem(diApp, AppIdx);
              end;
          end;
      end;
    end;

    SetLength(DisplayItems, Count);

    Cols := GetColumnCount;
    RowCount := (Count + Cols - 1) div Cols;
    for R := 0 to RowCount - 1 do
      ListBox1.Items.Add('');

    if Count > 0 then
      SelectApp(0)
    else
      SelectedAppIdx := -1;
  finally
    ListBox1.Items.EndUpdate;
  end;
  UpdateMostUsedPanel;
end;

procedure TForm1.SelectApp(NewIdx: Integer);
var
  Cols: Integer;
begin
  if Length(DisplayItems) = 0 then
  begin
    SelectedAppIdx := -1;
    Exit;
  end;

  if NewIdx < 0 then NewIdx := 0;
  if NewIdx > High(DisplayItems) then NewIdx := High(DisplayItems);

  Cols := GetColumnCount;
  SelectedAppIdx := NewIdx;
  ListBox1.ItemIndex := SelectedAppIdx div Cols;
  ListBox1.Invalidate;
end;

procedure TForm1.ActivateSelectedDisplayItem;
var
  Item: TDisplayItem;
begin
  if (SelectedAppIdx < 0) or (SelectedAppIdx > High(DisplayItems)) then Exit;
  Item := DisplayItems[SelectedAppIdx];

  case Item.Kind of
    diAddFolder:
      CreateNewFolder;
    diAddAppToFolder:
      EnterPickAppMode;
    diFolder:
      OpenFolder(Item.Index);
    diApp:
      if FolderState = fsFolderPickApp then
        AddAppToActiveFolder(Item.Index)
      else
        LaunchAppByIndex(Item.Index);
  end;
end;

procedure TForm1.ListBox1DrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  IconX, IconY, TextX, TextY, EffMode: Integer;
  Cols, Col, ColW, StartX, AvailW, ItemPos: Integer;
  CellRect: TRect;
  Item: TDisplayItem;
  App: TAppEntry;
  Fld: TFolderEntry;
  LabelTxt, InitialChar: string;
begin
  ListBox1.Canvas.Brush.Color := BgColor;
  ListBox1.Canvas.FillRect(ARect);

  Cols := GetColumnCount;
  AvailW := ARect.Right - ARect.Left;
  EffMode := GetEffectiveViewMode;

  if EffMode = 0 then
    ColW := AvailW div Cols
  else if EffMode = 1 then
  begin
    if Cols = 1 then ColW := AvailW else ColW := 74;
  end
  else
  begin
    if Cols = 1 then ColW := AvailW else ColW := 84;
  end;

  StartX := ARect.Left + ((AvailW - (Cols * ColW)) div 2);

  for Col := 0 to Cols - 1 do
  begin
    ItemPos := Index * Cols + Col;
    if ItemPos > High(DisplayItems) then Break;

    Item := DisplayItems[ItemPos];
    CellRect := Rect(
      StartX + Col * ColW + 2,
      ARect.Top + 2,
      StartX + (Col + 1) * ColW - 2,
      ARect.Bottom - 2
    );

    if ItemPos = SelectedAppIdx then
    begin
      ListBox1.Canvas.Brush.Color := AdjustShade(BgColor, 35);
      ListBox1.Canvas.FillRect(CellRect);
    end;

    // Botón "+"
    if Item.Kind in [diAddFolder, diAddAppToFolder] then
    begin
      IconX := CellRect.Left + ((CellRect.Right - CellRect.Left - 36) div 2);
      IconY := CellRect.Top + ((CellRect.Bottom - CellRect.Top - 36) div 2);
      DrawPlusIcon(ListBox1.Canvas, IconX, IconY, 36, AdjustShade(BgColor, 22), TextColor);
      Continue;
    end;

    // Carpeta
    if Item.Kind = diFolder then
    begin
      Fld := Folders[Item.Index];
      if EffMode = 0 then
      begin
        IconY := CellRect.Top + ((CellRect.Bottom - CellRect.Top - 24) div 2);
        DrawFolderIcon(ListBox1.Canvas, CellRect.Left + 6, IconY, 24, Fld.Color);
        ListBox1.Canvas.Brush.Style := bsClear;
        ListBox1.Canvas.Font.Size := 10;
        ListBox1.Canvas.Font.Color := TextColor;
        LabelTxt := FitTextToWidth(ListBox1.Canvas, Fld.Name, (CellRect.Right - CellRect.Left) - 42);
        TextY := CellRect.Top + ((CellRect.Bottom - CellRect.Top - ListBox1.Canvas.TextHeight(LabelTxt)) div 2);
        ListBox1.Canvas.TextOut(CellRect.Left + 38, TextY, LabelTxt);
      end
      else if EffMode = 1 then
      begin
        IconX := CellRect.Left + ((CellRect.Right - CellRect.Left - 36) div 2);
        IconY := CellRect.Top + ((CellRect.Bottom - CellRect.Top - 36) div 2);
        DrawFolderIcon(ListBox1.Canvas, IconX, IconY, 36, Fld.Color);
      end
      else
      begin
        IconX := CellRect.Left + ((CellRect.Right - CellRect.Left - 34) div 2);
        IconY := CellRect.Top + 7;
        DrawFolderIcon(ListBox1.Canvas, IconX, IconY, 34, Fld.Color);

        ListBox1.Canvas.Brush.Style := bsClear;
        ListBox1.Canvas.Font.Size := 8;
        ListBox1.Canvas.Font.Color := TextColor;
        LabelTxt := FitTextToWidth(ListBox1.Canvas, Fld.Name, (CellRect.Right - CellRect.Left) - 6);
        TextX := CellRect.Left + ((CellRect.Right - CellRect.Left - ListBox1.Canvas.TextWidth(LabelTxt)) div 2);
        TextY := IconY + 37;
        ListBox1.Canvas.TextOut(TextX, TextY, LabelTxt);
      end;
      Continue;
    end;

    // Aplicación
    EnsureAppIcon(Item.Index);
    App := AllApps[Item.Index];
    if EffMode = 0 then
    begin
      IconY := CellRect.Top + ((CellRect.Bottom - CellRect.Top - 24) div 2);
      if App.Icon <> nil then
        ListBox1.Canvas.StretchDraw(Rect(CellRect.Left + 6, IconY, CellRect.Left + 30, IconY + 24), App.Icon)
      else
      begin
        ListBox1.Canvas.Brush.Color := AdjustShade(BgColor, 25);
        ListBox1.Canvas.FillRect(Rect(CellRect.Left + 8, IconY + 2, CellRect.Left + 28, IconY + 22));
      end;

      ListBox1.Canvas.Brush.Style := bsClear;
      ListBox1.Canvas.Font.Size := 10;
      ListBox1.Canvas.Font.Color := TextColor;
      LabelTxt := FitTextToWidth(ListBox1.Canvas, App.Name, (CellRect.Right - CellRect.Left) - 42);
      TextY := CellRect.Top + ((CellRect.Bottom - CellRect.Top - ListBox1.Canvas.TextHeight(LabelTxt)) div 2);
      ListBox1.Canvas.TextOut(CellRect.Left + 38, TextY, LabelTxt);
    end
    else if EffMode = 1 then
    begin
      IconX := CellRect.Left + ((CellRect.Right - CellRect.Left - 36) div 2);
      IconY := CellRect.Top + ((CellRect.Bottom - CellRect.Top - 36) div 2);
      if App.Icon <> nil then
        ListBox1.Canvas.StretchDraw(Rect(IconX, IconY, IconX + 36, IconY + 36), App.Icon)
      else
      begin
        ListBox1.Canvas.Brush.Color := AdjustShade(BgColor, 25);
        ListBox1.Canvas.FillRect(Rect(IconX, IconY, IconX + 36, IconY + 36));
        ListBox1.Canvas.Brush.Style := bsClear;
        ListBox1.Canvas.Font.Size := 12;
        ListBox1.Canvas.Font.Color := TextColor;
        InitialChar := UpperCase(Copy(App.Name, 1, 1));
        TextX := IconX + ((36 - ListBox1.Canvas.TextWidth(InitialChar)) div 2);
        TextY := IconY + ((36 - ListBox1.Canvas.TextHeight(InitialChar)) div 2);
        ListBox1.Canvas.TextOut(TextX, TextY, InitialChar);
      end;
    end
    else
    begin
      IconX := CellRect.Left + ((CellRect.Right - CellRect.Left - 32) div 2);
      IconY := CellRect.Top + 8;
      if App.Icon <> nil then
        ListBox1.Canvas.StretchDraw(Rect(IconX, IconY, IconX + 32, IconY + 32), App.Icon)
      else
      begin
        ListBox1.Canvas.Brush.Color := AdjustShade(BgColor, 25);
        ListBox1.Canvas.FillRect(Rect(IconX, IconY, IconX + 32, IconY + 32));
        ListBox1.Canvas.Brush.Style := bsClear;
        ListBox1.Canvas.Font.Size := 11;
        ListBox1.Canvas.Font.Color := TextColor;
        InitialChar := UpperCase(Copy(App.Name, 1, 1));
        TextX := IconX + ((32 - ListBox1.Canvas.TextWidth(InitialChar)) div 2);
        TextY := IconY + ((32 - ListBox1.Canvas.TextHeight(InitialChar)) div 2);
        ListBox1.Canvas.TextOut(TextX, TextY, InitialChar);
      end;

      ListBox1.Canvas.Brush.Style := bsClear;
      ListBox1.Canvas.Font.Size := 8;
      ListBox1.Canvas.Font.Color := TextColor;
      LabelTxt := FitTextToWidth(ListBox1.Canvas, App.Name, (CellRect.Right - CellRect.Left) - 6);
      TextX := CellRect.Left + ((CellRect.Right - CellRect.Left - ListBox1.Canvas.TextWidth(LabelTxt)) div 2);
      TextY := IconY + 36;
      ListBox1.Canvas.TextOut(TextX, TextY, LabelTxt);
    end;
  end;
end;

procedure TForm1.Edit1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Cols: Integer;
  Ini: TIniFile;
begin
  Cols := GetColumnCount;
  case Key of
    VK_DOWN:
      begin
        SelectApp(SelectedAppIdx + Cols);
        Key := 0;
      end;
    VK_UP:
      begin
        SelectApp(SelectedAppIdx - Cols);
        Key := 0;
      end;
    VK_RIGHT:
      if Cols > 1 then
      begin
        SelectApp(SelectedAppIdx + 1);
        Key := 0;
      end;
    VK_LEFT:
      if Cols > 1 then
      begin
        SelectApp(SelectedAppIdx - 1);
        Key := 0;
      end;
    VK_BACK:
      if (Edit1.Text = '') and (FolderState <> fsNormal) then
      begin
        BtnFolderBackClick(nil);
        Key := 0;
      end;
    VK_F11:
      begin
        FullscreenMode := not FullscreenMode;
        Ini := TIniFile.Create(GetConfigFilePath);
        try
          Ini.WriteBool('Appearance', 'Fullscreen', FullscreenMode);
        finally
          Ini.Free;
        end;
        FormShow(nil);
        Key := 0;
      end;
    VK_ESCAPE:
      HideLauncher;
    VK_RETURN:
      ActivateSelectedDisplayItem;
  end;
end;

procedure TForm1.ListBox1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Row, Col, Cols, ColW, StartX, AvailW, ClickedIdx, EffMode: Integer;
  Item: TDisplayItem;
begin
  Row := ListBox1.ItemAtPos(Point(X, Y), True);
  if Row < 0 then Exit;

  Cols := GetColumnCount;
  AvailW := ListBox1.ClientWidth;
  if AvailW <= 0 then Exit;

  EffMode := GetEffectiveViewMode;
  if EffMode = 0 then
    ColW := AvailW div Cols
  else if EffMode = 1 then
  begin
    if Cols = 1 then ColW := AvailW else ColW := 74;
  end
  else
  begin
    if Cols = 1 then ColW := AvailW else ColW := 84;
  end;

  StartX := (AvailW - (Cols * ColW)) div 2;
  Col := (X - StartX) div ColW;
  if Col < 0 then Col := 0;
  if Col >= Cols then Col := Cols - 1;

  ClickedIdx := Row * Cols + Col;
  if ClickedIdx <= High(DisplayItems) then
  begin
    SelectApp(ClickedIdx);
    Item := DisplayItems[ClickedIdx];

    if Button = mbLeft then
    begin
      if Item.Kind = diAddFolder then
        CreateNewFolder
      else if Item.Kind = diAddAppToFolder then
        EnterPickAppMode
      else if Item.Kind = diFolder then
        OpenFolder(Item.Index);
    end
    else if Button = mbRight then
    begin
      if Item.Kind = diFolder then
      begin
        RightClickedFolderIdx := Item.Index;
        FolderPopupMenu.PopUp;
      end
      else if Item.Kind = diApp then
        AppPopupMenu.PopUp;
    end;
  end;
end;

procedure TForm1.ListBox1DblClick(Sender: TObject);
begin
  ActivateSelectedDisplayItem;
end;

{ Menús contextuales de aplicaciones y carpetas }

procedure TForm1.AppPopupMenuPopup(Sender: TObject);
var
  AppIdx: Integer;
  Ini: TIniFile;
  CustomPath: string;
begin
  MenuItemRestoreIcon.Enabled := False;
  MenuItemRemoveFromFolder.Visible := (FolderState = fsFolderContent) and (Trim(Edit1.Text) = '');

  if (SelectedAppIdx < 0) or (SelectedAppIdx > High(DisplayItems)) then Exit;
  if DisplayItems[SelectedAppIdx].Kind <> diApp then Exit;
  AppIdx := DisplayItems[SelectedAppIdx].Index;

  Ini := TIniFile.Create(GetConfigFilePath);
  try
    CustomPath := Ini.ReadString('CustomIcons',
      MakeAppKey(AllApps[AppIdx].Name, AllApps[AppIdx].ExecCmd), '');
    MenuItemRestoreIcon.Enabled := (CustomPath <> '');
  finally
    Ini.Free;
  end;
end;

procedure TForm1.MenuItemChangeIconClick(Sender: TObject);
var
  AppIdx: Integer;
  Dlg: TOpenDialog;
  NewIcon: TGraphic;
  Ini: TIniFile;
  IconsDir, AppKey, OldPath, DestPath: string;
  SrcStream, DstStream: TFileStream;
begin
  if (SelectedAppIdx < 0) or (SelectedAppIdx > High(DisplayItems)) then Exit;
  if DisplayItems[SelectedAppIdx].Kind <> diApp then Exit;
  AppIdx := DisplayItems[SelectedAppIdx].Index;

  IsOpeningSettings := True;
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := 'Select Icon for ' + AllApps[AppIdx].Name;
    Dlg.Filter := 'Icons (*.png;*.svg;*.svgz;*.webp;*.xpm;*.ico;*.bmp;*.jpg;*.jpeg)|*.png;*.svg;*.svgz;*.webp;*.xpm;*.ico;*.bmp;*.jpg;*.jpeg|All files (*.*)|*.*';
    if DirectoryExists('/usr/share/icons') then
      Dlg.InitialDir := '/usr/share/icons'
    else if DirectoryExists('/usr/share/pixmaps') then
      Dlg.InitialDir := '/usr/share/pixmaps';

    if Dlg.Execute then
    begin
      NewIcon := LoadAppIcon(Dlg.FileName);
      if NewIcon <> nil then
      begin
        IconsDir := GetConfigDir + 'icons/';
        ForceDirectories(IconsDir);
        AppKey := MakeAppKey(AllApps[AppIdx].Name, AllApps[AppIdx].ExecCmd);
        DestPath := IconsDir + AppKey + LowerCase(ExtractFileExt(Dlg.FileName));

        Ini := TIniFile.Create(GetConfigFilePath);
        try
          OldPath := Ini.ReadString('CustomIcons', AppKey, '');
          if (OldPath <> '') and (ExpandFileName(OldPath) <> ExpandFileName(DestPath)) and
             (Pos(ExpandFileName(IconsDir), ExpandFileName(OldPath)) = 1) and FileExists(OldPath) then
            DeleteFile(OldPath);

          if ExpandFileName(Dlg.FileName) <> ExpandFileName(DestPath) then
          begin
            SrcStream := TFileStream.Create(Dlg.FileName, fmOpenRead or fmShareDenyWrite);
            try
              DstStream := TFileStream.Create(DestPath, fmCreate);
              try
                DstStream.CopyFrom(SrcStream, 0);
              finally
                DstStream.Free;
              end;
            finally
              SrcStream.Free;
            end;
          end;

          Ini.WriteString('CustomIcons', AppKey, DestPath);
        finally
          Ini.Free;
        end;

        if AllApps[AppIdx].Icon <> nil then
          AllApps[AppIdx].Icon.Free;
        AllApps[AppIdx].Icon := NewIcon;
        AllApps[AppIdx].IconName := DestPath;
        AllApps[AppIdx].IconLoaded := True;

        ListBox1.Invalidate;
        PaintBoxMostUsed.Invalidate;
      end
      else
        ShowMessage('Could not load that image format. Try a .png, .xpm or .ico file.');
    end;
  finally
    Dlg.Free;
    IsOpeningSettings := False;
    ShowTick := GetTickCount64;
    Edit1.SetFocus;
  end;
end;

procedure TForm1.MenuItemRestoreIconClick(Sender: TObject);
var
  AppIdx: Integer;
  AppKey, OldPath, IconsDir: string;
  Ini: TIniFile;
begin
  if (SelectedAppIdx < 0) or (SelectedAppIdx > High(DisplayItems)) then Exit;
  if DisplayItems[SelectedAppIdx].Kind <> diApp then Exit;
  AppIdx := DisplayItems[SelectedAppIdx].Index;

  AppKey := MakeAppKey(AllApps[AppIdx].Name, AllApps[AppIdx].ExecCmd);
  IconsDir := GetConfigDir + 'icons/';

  Ini := TIniFile.Create(GetConfigFilePath);
  try
    OldPath := Ini.ReadString('CustomIcons', AppKey, '');
    if (OldPath <> '') and (Pos(ExpandFileName(IconsDir), ExpandFileName(OldPath)) = 1) and FileExists(OldPath) then
      DeleteFile(OldPath);
    Ini.DeleteKey('CustomIcons', AppKey);
  finally
    Ini.Free;
  end;

  if AllApps[AppIdx].Icon <> nil then
    AllApps[AppIdx].Icon.Free;
  AllApps[AppIdx].Icon := LoadAppIcon(AllApps[AppIdx].DefaultIconName);
  AllApps[AppIdx].IconLoaded := True;
  AllApps[AppIdx].IconName := AllApps[AppIdx].DefaultIconName;

  ListBox1.Invalidate;
  PaintBoxMostUsed.Invalidate;
end;

procedure TForm1.MenuItemRenameFolderClick(Sender: TObject);
var
  NewName: string;
begin
  if (RightClickedFolderIdx < 0) or (RightClickedFolderIdx > High(Folders)) then Exit;
  IsOpeningSettings := True;
  try
    NewName := Folders[RightClickedFolderIdx].Name;
    if InputQuery('Rename Folder', 'New folder name:', NewName) then
    begin
      NewName := Trim(NewName);
      if NewName <> '' then
      begin
        Folders[RightClickedFolderIdx].Name := NewName;
        SaveFolders;
        ListBox1.Invalidate;
      end;
    end;
  finally
    IsOpeningSettings := False;
    ShowTick := GetTickCount64;
    Edit1.SetFocus;
  end;
end;

procedure TForm1.MenuItemFolderColorClick(Sender: TObject);
var
  Dlg: TColorDialog;
begin
  if (RightClickedFolderIdx < 0) or (RightClickedFolderIdx > High(Folders)) then Exit;
  IsOpeningSettings := True;
  Dlg := TColorDialog.Create(Self);
  try
    Dlg.Color := Folders[RightClickedFolderIdx].Color;
    if Dlg.Execute then
    begin
      Folders[RightClickedFolderIdx].Color := Dlg.Color;
      SaveFolders;
      ListBox1.Invalidate;
    end;
  finally
    Dlg.Free;
    IsOpeningSettings := False;
    ShowTick := GetTickCount64;
    Edit1.SetFocus;
  end;
end;

procedure TForm1.MenuItemDeleteFolderClick(Sender: TObject);
var
  I: Integer;
begin
  if (RightClickedFolderIdx < 0) or (RightClickedFolderIdx > High(Folders)) then Exit;
  for I := RightClickedFolderIdx to High(Folders) - 1 do
    Folders[I] := Folders[I + 1];
  SetLength(Folders, Length(Folders) - 1);
  RightClickedFolderIdx := -1;
  SaveFolders;
  FilterApps(Edit1.Text);
end;

procedure TForm1.MenuItemRemoveFromFolderClick(Sender: TObject);
var
  AppIdx, I, FoundPos: Integer;
  TargetKey: string;
begin
  if (FolderState <> fsFolderContent) then Exit;
  if (ActiveFolderIdx < 0) or (ActiveFolderIdx > High(Folders)) then Exit;
  if (SelectedAppIdx < 0) or (SelectedAppIdx > High(DisplayItems)) then Exit;
  if DisplayItems[SelectedAppIdx].Kind <> diApp then Exit;

  AppIdx := DisplayItems[SelectedAppIdx].Index;
  TargetKey := MakeAppKey(AllApps[AppIdx].Name, AllApps[AppIdx].ExecCmd);

  FoundPos := -1;
  for I := 0 to High(Folders[ActiveFolderIdx].AppKeys) do
    if Folders[ActiveFolderIdx].AppKeys[I] = TargetKey then
    begin
      FoundPos := I;
      Break;
    end;

  if FoundPos >= 0 then
  begin
    for I := FoundPos to High(Folders[ActiveFolderIdx].AppKeys) - 1 do
      Folders[ActiveFolderIdx].AppKeys[I] := Folders[ActiveFolderIdx].AppKeys[I + 1];
    SetLength(Folders[ActiveFolderIdx].AppKeys, Length(Folders[ActiveFolderIdx].AppKeys) - 1);
    SaveFolders;
    FilterApps(Edit1.Text);
  end;
end;

{ TSettingsForm - Ventana de configuración }

constructor TSettingsForm.CreateNew(AOwner: TComponent; Num: Integer = 0);
var
  BottomPad: TPanel;
begin
  inherited CreateNew(AOwner, Num);
  Caption := 'Settings';
  Width := 436;
  Height := 480;
  Position := poScreenCenter;
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu];
  ShowInTaskBar := stNever;
  Color := $00222222;
  Font.Color := clWhite;

  AlphaBlend := True;
  AlphaBlendValue := 15;

  FadeTimer := TTimer.Create(Self);
  FadeTimer.Interval := 16;
  FadeTimer.OnTimer := @FadeTimerTick;
  FadeTimer.Enabled := True;

  ScrollBox := TScrollBox.Create(Self);
  ScrollBox.Parent := Self;
  ScrollBox.Align := alClient;
  ScrollBox.BorderStyle := bsNone;
  ScrollBox.Color := $00222222;
  ScrollBox.HorzScrollBar.Visible := False;
  ScrollBox.VertScrollBar.Tracking := True;
  ScrollBox.VertScrollBar.Smooth := True;

  // Perfil
  BtnChangeUser := TPanel.Create(Self);
  BtnChangeUser.Parent := ScrollBox;
  BtnChangeUser.Left := 20;
  BtnChangeUser.Top := 20;
  BtnChangeUser.Width := 184;
  BtnChangeUser.Height := 38;
  BtnChangeUser.BevelOuter := bvNone;
  BtnChangeUser.Color := $003A3A3A;
  BtnChangeUser.Font.Color := clWhite;
  BtnChangeUser.Font.Size := 10;
  BtnChangeUser.Font.Style := [fsBold];
  BtnChangeUser.Caption := 'Change Username';
  BtnChangeUser.Cursor := crHandPoint;
  BtnChangeUser.OnClick := @BtnChangeUserClick;

  BtnChangeAvatar := TPanel.Create(Self);
  BtnChangeAvatar.Parent := ScrollBox;
  BtnChangeAvatar.Left := 216;
  BtnChangeAvatar.Top := 20;
  BtnChangeAvatar.Width := 184;
  BtnChangeAvatar.Height := 38;
  BtnChangeAvatar.BevelOuter := bvNone;
  BtnChangeAvatar.Color := $003A3A3A;
  BtnChangeAvatar.Font.Color := clWhite;
  BtnChangeAvatar.Font.Size := 10;
  BtnChangeAvatar.Font.Style := [fsBold];
  BtnChangeAvatar.Caption := 'Change Avatar';
  BtnChangeAvatar.Cursor := crHandPoint;
  BtnChangeAvatar.OnClick := @BtnChangeAvatarClick;

  // Modo de vista
  LblViewMode := TLabel.Create(Self);
  LblViewMode.Parent := ScrollBox;
  LblViewMode.Left := 20;
  LblViewMode.Top := 78;
  LblViewMode.Font.Color := clWhite;
  LblViewMode.Font.Size := 10;
  LblViewMode.Font.Style := [fsBold];
  LblViewMode.Caption := 'App Layout Mode:';

  BtnModeList := TPanel.Create(Self);
  BtnModeList.Parent := ScrollBox;
  BtnModeList.Left := 20;
  BtnModeList.Top := 104;
  BtnModeList.Width := 120;
  BtnModeList.Height := 38;
  BtnModeList.BevelOuter := bvNone;
  BtnModeList.Font.Color := clWhite;
  BtnModeList.Font.Size := 9;
  BtnModeList.Font.Style := [fsBold];
  BtnModeList.Caption := 'List';
  BtnModeList.Tag := 0;
  BtnModeList.Cursor := crHandPoint;
  BtnModeList.OnClick := @BtnModeClick;

  BtnModeIcons := TPanel.Create(Self);
  BtnModeIcons.Parent := ScrollBox;
  BtnModeIcons.Left := 150;
  BtnModeIcons.Top := 104;
  BtnModeIcons.Width := 120;
  BtnModeIcons.Height := 38;
  BtnModeIcons.BevelOuter := bvNone;
  BtnModeIcons.Font.Color := clWhite;
  BtnModeIcons.Font.Size := 9;
  BtnModeIcons.Font.Style := [fsBold];
  BtnModeIcons.Caption := 'Icons Only';
  BtnModeIcons.Tag := 1;
  BtnModeIcons.Cursor := crHandPoint;
  BtnModeIcons.OnClick := @BtnModeClick;

  BtnModeGrid := TPanel.Create(Self);
  BtnModeGrid.Parent := ScrollBox;
  BtnModeGrid.Left := 280;
  BtnModeGrid.Top := 104;
  BtnModeGrid.Width := 120;
  BtnModeGrid.Height := 38;
  BtnModeGrid.BevelOuter := bvNone;
  BtnModeGrid.Font.Color := clWhite;
  BtnModeGrid.Font.Size := 9;
  BtnModeGrid.Font.Style := [fsBold];
  BtnModeGrid.Caption := 'Icons & Text';
  BtnModeGrid.Tag := 2;
  BtnModeGrid.Cursor := crHandPoint;
  BtnModeGrid.OnClick := @BtnModeClick;

  // Colores
  LblColors := TLabel.Create(Self);
  LblColors.Parent := ScrollBox;
  LblColors.Left := 20;
  LblColors.Top := 162;
  LblColors.Font.Color := clWhite;
  LblColors.Font.Size := 10;
  LblColors.Font.Style := [fsBold];
  LblColors.Caption := 'Menu Colors:';

  BtnBgColor := TPanel.Create(Self);
  BtnBgColor.Parent := ScrollBox;
  BtnBgColor.Left := 20;
  BtnBgColor.Top := 188;
  BtnBgColor.Width := 184;
  BtnBgColor.Height := 38;
  BtnBgColor.BevelOuter := bvNone;
  BtnBgColor.Color := $003A3A3A;
  BtnBgColor.Font.Color := clWhite;
  BtnBgColor.Font.Size := 10;
  BtnBgColor.Font.Style := [fsBold];
  BtnBgColor.Caption := 'Background Color';
  BtnBgColor.Cursor := crHandPoint;
  BtnBgColor.OnClick := @BtnBgColorClick;

  BtnTextColor := TPanel.Create(Self);
  BtnTextColor.Parent := ScrollBox;
  BtnTextColor.Left := 216;
  BtnTextColor.Top := 188;
  BtnTextColor.Width := 184;
  BtnTextColor.Height := 38;
  BtnTextColor.BevelOuter := bvNone;
  BtnTextColor.Color := $003A3A3A;
  BtnTextColor.Font.Color := clWhite;
  BtnTextColor.Font.Size := 10;
  BtnTextColor.Font.Style := [fsBold];
  BtnTextColor.Caption := 'Text Color';
  BtnTextColor.Cursor := crHandPoint;
  BtnTextColor.OnClick := @BtnTextColorClick;

  // Transparencia
  LblTransparency := TLabel.Create(Self);
  LblTransparency.Parent := ScrollBox;
  LblTransparency.Left := 20;
  LblTransparency.Top := 246;
  LblTransparency.Font.Color := clWhite;
  LblTransparency.Font.Size := 10;
  LblTransparency.Font.Style := [fsBold];
  LblTransparency.Caption := 'Transparency: ' + IntToStr(Form1.Transparency) + '%';

  TrackTransparency := TTrackBar.Create(Self);
  TrackTransparency.Parent := ScrollBox;
  TrackTransparency.Left := 20;
  TrackTransparency.Top := 270;
  TrackTransparency.Width := 380;
  TrackTransparency.Min := 0;
  TrackTransparency.Max := 90;
  TrackTransparency.TickStyle := tsNone;
  TrackTransparency.Position := Form1.Transparency;
  TrackTransparency.OnChange := @TrackTransparencyChange;

  // Posición y dimensiones
  LblPosition := TLabel.Create(Self);
  LblPosition.Parent := ScrollBox;
  LblPosition.Left := 20;
  LblPosition.Top := 322;
  LblPosition.Font.Color := clWhite;
  LblPosition.Font.Size := 10;
  LblPosition.Font.Style := [fsBold];
  LblPosition.Caption := 'Menu Position:';

  BtnPosLeft := TPanel.Create(Self);
  BtnPosLeft.Parent := ScrollBox;
  BtnPosLeft.Left := 20;
  BtnPosLeft.Top := 348;
  BtnPosLeft.Width := 120;
  BtnPosLeft.Height := 38;
  BtnPosLeft.BevelOuter := bvNone;
  BtnPosLeft.Font.Color := clWhite;
  BtnPosLeft.Font.Size := 9;
  BtnPosLeft.Font.Style := [fsBold];
  BtnPosLeft.Caption := 'Left';
  BtnPosLeft.Tag := 0;
  BtnPosLeft.Cursor := crHandPoint;
  BtnPosLeft.OnClick := @BtnPosClick;

  BtnPosCenter := TPanel.Create(Self);
  BtnPosCenter.Parent := ScrollBox;
  BtnPosCenter.Left := 150;
  BtnPosCenter.Top := 348;
  BtnPosCenter.Width := 120;
  BtnPosCenter.Height := 38;
  BtnPosCenter.BevelOuter := bvNone;
  BtnPosCenter.Font.Color := clWhite;
  BtnPosCenter.Font.Size := 9;
  BtnPosCenter.Font.Style := [fsBold];
  BtnPosCenter.Caption := 'Center';
  BtnPosCenter.Tag := 1;
  BtnPosCenter.Cursor := crHandPoint;
  BtnPosCenter.OnClick := @BtnPosClick;

  BtnPosRight := TPanel.Create(Self);
  BtnPosRight.Parent := ScrollBox;
  BtnPosRight.Left := 280;
  BtnPosRight.Top := 348;
  BtnPosRight.Width := 120;
  BtnPosRight.Height := 38;
  BtnPosRight.BevelOuter := bvNone;
  BtnPosRight.Font.Color := clWhite;
  BtnPosRight.Font.Size := 9;
  BtnPosRight.Font.Style := [fsBold];
  BtnPosRight.Caption := 'Right';
  BtnPosRight.Tag := 2;
  BtnPosRight.Cursor := crHandPoint;
  BtnPosRight.OnClick := @BtnPosClick;

  LblHeight := TLabel.Create(Self);
  LblHeight.Parent := ScrollBox;
  LblHeight.Left := 20;
  LblHeight.Top := 406;
  LblHeight.Font.Color := clWhite;
  LblHeight.Font.Size := 10;
  LblHeight.Font.Style := [fsBold];
  LblHeight.Caption := 'Menu Height: ' + IntToStr(Form1.MenuHeightPct) + '%';

  TrackHeight := TTrackBar.Create(Self);
  TrackHeight.Parent := ScrollBox;
  TrackHeight.Left := 20;
  TrackHeight.Top := 430;
  TrackHeight.Width := 380;
  TrackHeight.Min := 1;
  TrackHeight.Max := 100;
  TrackHeight.TickStyle := tsNone;
  TrackHeight.Position := Form1.MenuHeightPct;
  TrackHeight.OnChange := @TrackHeightChange;

  LblWidth := TLabel.Create(Self);
  LblWidth.Parent := ScrollBox;
  LblWidth.Left := 20;
  LblWidth.Top := 472;
  LblWidth.Font.Color := clWhite;
  LblWidth.Font.Size := 10;
  LblWidth.Font.Style := [fsBold];
  LblWidth.Caption := 'Menu Width: ' + IntToStr(Form1.MenuWidthPct) + '%';

  TrackWidth := TTrackBar.Create(Self);
  TrackWidth.Parent := ScrollBox;
  TrackWidth.Left := 20;
  TrackWidth.Top := 496;
  TrackWidth.Width := 380;
  TrackWidth.Min := 1;
  TrackWidth.Max := 100;
  TrackWidth.TickStyle := tsNone;
  TrackWidth.Position := Form1.MenuWidthPct;
  TrackWidth.OnChange := @TrackWidthChange;

  // Pantalla completa y más usadas
  LblFullscreen := TLabel.Create(Self);
  LblFullscreen.Parent := ScrollBox;
  LblFullscreen.Left := 20;
  LblFullscreen.Top := 542;
  LblFullscreen.Font.Color := clWhite;
  LblFullscreen.Font.Size := 10;
  LblFullscreen.Font.Style := [fsBold];
  LblFullscreen.Caption := 'Fullscreen Mode:';

  BtnFullscreenOff := TPanel.Create(Self);
  BtnFullscreenOff.Parent := ScrollBox;
  BtnFullscreenOff.Left := 20;
  BtnFullscreenOff.Top := 568;
  BtnFullscreenOff.Width := 184;
  BtnFullscreenOff.Height := 38;
  BtnFullscreenOff.BevelOuter := bvNone;
  BtnFullscreenOff.Font.Color := clWhite;
  BtnFullscreenOff.Font.Size := 9;
  BtnFullscreenOff.Font.Style := [fsBold];
  BtnFullscreenOff.Caption := 'Off';
  BtnFullscreenOff.Tag := 0;
  BtnFullscreenOff.Cursor := crHandPoint;
  BtnFullscreenOff.OnClick := @BtnFullscreenClick;

  BtnFullscreenOn := TPanel.Create(Self);
  BtnFullscreenOn.Parent := ScrollBox;
  BtnFullscreenOn.Left := 216;
  BtnFullscreenOn.Top := 568;
  BtnFullscreenOn.Width := 184;
  BtnFullscreenOn.Height := 38;
  BtnFullscreenOn.BevelOuter := bvNone;
  BtnFullscreenOn.Font.Color := clWhite;
  BtnFullscreenOn.Font.Size := 9;
  BtnFullscreenOn.Font.Style := [fsBold];
  BtnFullscreenOn.Caption := 'On';
  BtnFullscreenOn.Tag := 1;
  BtnFullscreenOn.Cursor := crHandPoint;
  BtnFullscreenOn.OnClick := @BtnFullscreenClick;

  LblMostUsed := TLabel.Create(Self);
  LblMostUsed.Parent := ScrollBox;
  LblMostUsed.Left := 20;
  LblMostUsed.Top := 622;
  LblMostUsed.Font.Color := clWhite;
  LblMostUsed.Font.Size := 10;
  LblMostUsed.Font.Style := [fsBold];
  LblMostUsed.Caption := 'Most Used Apps:';

  BtnMostUsedOff := TPanel.Create(Self);
  BtnMostUsedOff.Parent := ScrollBox;
  BtnMostUsedOff.Left := 20;
  BtnMostUsedOff.Top := 648;
  BtnMostUsedOff.Width := 184;
  BtnMostUsedOff.Height := 38;
  BtnMostUsedOff.BevelOuter := bvNone;
  BtnMostUsedOff.Font.Color := clWhite;
  BtnMostUsedOff.Font.Size := 9;
  BtnMostUsedOff.Font.Style := [fsBold];
  BtnMostUsedOff.Caption := 'Off';
  BtnMostUsedOff.Tag := 0;
  BtnMostUsedOff.Cursor := crHandPoint;
  BtnMostUsedOff.OnClick := @BtnMostUsedClick;

  BtnMostUsedOn := TPanel.Create(Self);
  BtnMostUsedOn.Parent := ScrollBox;
  BtnMostUsedOn.Left := 216;
  BtnMostUsedOn.Top := 648;
  BtnMostUsedOn.Width := 184;
  BtnMostUsedOn.Height := 38;
  BtnMostUsedOn.BevelOuter := bvNone;
  BtnMostUsedOn.Font.Color := clWhite;
  BtnMostUsedOn.Font.Size := 9;
  BtnMostUsedOn.Font.Style := [fsBold];
  BtnMostUsedOn.Caption := 'On';
  BtnMostUsedOn.Tag := 1;
  BtnMostUsedOn.Cursor := crHandPoint;
  BtnMostUsedOn.OnClick := @BtnMostUsedClick;

  // Restaurar valores por defecto
  BtnRestoreDefaults := TPanel.Create(Self);
  BtnRestoreDefaults.Parent := ScrollBox;
  BtnRestoreDefaults.Left := 20;
  BtnRestoreDefaults.Top := 706;
  BtnRestoreDefaults.Width := 380;
  BtnRestoreDefaults.Height := 38;
  BtnRestoreDefaults.BevelOuter := bvNone;
  BtnRestoreDefaults.Color := $003A3A3A;
  BtnRestoreDefaults.Font.Color := clWhite;
  BtnRestoreDefaults.Font.Size := 10;
  BtnRestoreDefaults.Font.Style := [fsBold];
  BtnRestoreDefaults.Caption := 'Restore Defaults';
  BtnRestoreDefaults.Cursor := crHandPoint;
  BtnRestoreDefaults.OnClick := @BtnRestoreDefaultsClick;

  BottomPad := TPanel.Create(Self);
  BottomPad.Parent := ScrollBox;
  BottomPad.Left := 20;
  BottomPad.Top := 756;
  BottomPad.Width := 10;
  BottomPad.Height := 16;
  BottomPad.BevelOuter := bvNone;
  BottomPad.Color := $00222222;

  UpdatePosButtons;
  UpdateModeButtons;
  UpdateFullscreenButtons;
  UpdateMostUsedButtons;
end;

procedure TSettingsForm.UpdateModeButtons;
begin
  if Form1.ViewMode = 0 then BtnModeList.Color := $00606060 else BtnModeList.Color := $00333333;
  if Form1.ViewMode = 1 then BtnModeIcons.Color := $00606060 else BtnModeIcons.Color := $00333333;
  if Form1.ViewMode = 2 then BtnModeGrid.Color := $00606060 else BtnModeGrid.Color := $00333333;
end;

procedure TSettingsForm.BtnModeClick(Sender: TObject);
var
  SelectedMode: Integer;
  Ini: TIniFile;
begin
  SelectedMode := TPanel(Sender).Tag;
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteInteger('Appearance', 'ViewMode', SelectedMode);
  finally
    Ini.Free;
  end;
  Form1.ApplyViewMode(SelectedMode);
  UpdateModeButtons;
end;

procedure TSettingsForm.FadeTimerTick(Sender: TObject);
begin
  if AlphaBlendValue < 240 then
    AlphaBlendValue := AlphaBlendValue + 15
  else
  begin
    AlphaBlendValue := 255;
    AlphaBlend := False;
    FadeTimer.Enabled := False;
  end;
end;

procedure TSettingsForm.BtnChangeUserClick(Sender: TObject);
var
  NewName: string;
  Ini: TIniFile;
begin
  NewName := Form1.LblUser.Caption;
  if InputQuery('Change Username', 'Enter new username:', NewName) then
  begin
    NewName := Trim(NewName);
    if NewName <> '' then
    begin
      Ini := TIniFile.Create(GetConfigFilePath);
      try
        Ini.WriteString('Profile', 'UserName', NewName);
      finally
        Ini.Free;
      end;
      Form1.LblUser.Caption := NewName;
      Form1.CenterUserPanel;
    end;
  end;
end;

procedure TSettingsForm.BtnChangeAvatarClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  DestPath: string;
  SrcStream, DstStream: TFileStream;
  Ini: TIniFile;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := 'Select Profile Picture';
    Dlg.Filter := 'Images (*.png;*.jpg;*.jpeg;*.bmp;*.xpm)|*.png;*.jpg;*.jpeg;*.bmp;*.xpm|All files (*.*)|*.*';
    if Dlg.Execute then
    begin
      DestPath := GetConfigDir + 'avatar' + LowerCase(ExtractFileExt(Dlg.FileName));
      SrcStream := TFileStream.Create(Dlg.FileName, fmOpenRead or fmShareDenyWrite);
      try
        DstStream := TFileStream.Create(DestPath, fmCreate);
        try
          DstStream.CopyFrom(SrcStream, 0);
        finally
          DstStream.Free;
        end;
      finally
        SrcStream.Free;
      end;

      Ini := TIniFile.Create(GetConfigFilePath);
      try
        Ini.WriteString('Profile', 'Avatar', DestPath);
      finally
        Ini.Free;
      end;

      Form1.CurrentAvatarPath := DestPath;
      Form1.LoadAvatar(DestPath);
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TSettingsForm.BtnBgColorClick(Sender: TObject);
var
  Dlg: TColorDialog;
  Ini: TIniFile;
begin
  Dlg := TColorDialog.Create(Self);
  try
    Dlg.Color := Form1.BgColor;
    if Dlg.Execute then
    begin
      Form1.BgColor := Dlg.Color;
      Ini := TIniFile.Create(GetConfigFilePath);
      try
        Ini.WriteInteger('Appearance', 'BgColor', Integer(Form1.BgColor));
      finally
        Ini.Free;
      end;
      Form1.ApplyTheme;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TSettingsForm.BtnTextColorClick(Sender: TObject);
var
  Dlg: TColorDialog;
  Ini: TIniFile;
begin
  Dlg := TColorDialog.Create(Self);
  try
    Dlg.Color := Form1.TextColor;
    if Dlg.Execute then
    begin
      Form1.TextColor := Dlg.Color;
      Ini := TIniFile.Create(GetConfigFilePath);
      try
        Ini.WriteInteger('Appearance', 'TextColor', Integer(Form1.TextColor));
      finally
        Ini.Free;
      end;
      Form1.ApplyTheme;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TSettingsForm.TrackTransparencyChange(Sender: TObject);
var
  Ini: TIniFile;
begin
  Form1.Transparency := TrackTransparency.Position;
  LblTransparency.Caption := 'Transparency: ' + IntToStr(Form1.Transparency) + '%';

  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteInteger('Appearance', 'Transparency', Form1.Transparency);
  finally
    Ini.Free;
  end;
end;

procedure TSettingsForm.UpdatePosButtons;
begin
  if Form1.MenuPosition = 0 then BtnPosLeft.Color := $00606060 else BtnPosLeft.Color := $00333333;
  if Form1.MenuPosition = 1 then BtnPosCenter.Color := $00606060 else BtnPosCenter.Color := $00333333;
  if Form1.MenuPosition = 2 then BtnPosRight.Color := $00606060 else BtnPosRight.Color := $00333333;
end;

procedure TSettingsForm.BtnPosClick(Sender: TObject);
var
  SelectedPos: Integer;
  Ini: TIniFile;
begin
  SelectedPos := TPanel(Sender).Tag;
  Form1.MenuPosition := SelectedPos;
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteInteger('Appearance', 'Position', SelectedPos);
  finally
    Ini.Free;
  end;
  UpdatePosButtons;
end;

procedure TSettingsForm.TrackHeightChange(Sender: TObject);
var
  Ini: TIniFile;
begin
  Form1.MenuHeightPct := TrackHeight.Position;
  LblHeight.Caption := 'Menu Height: ' + IntToStr(Form1.MenuHeightPct) + '%';

  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteInteger('Appearance', 'HeightPct', Form1.MenuHeightPct);
  finally
    Ini.Free;
  end;
end;

procedure TSettingsForm.TrackWidthChange(Sender: TObject);
var
  Ini: TIniFile;
begin
  Form1.MenuWidthPct := TrackWidth.Position;
  LblWidth.Caption := 'Menu Width: ' + IntToStr(Form1.MenuWidthPct) + '%';

  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteInteger('Appearance', 'WidthPct', Form1.MenuWidthPct);
  finally
    Ini.Free;
  end;
end;

procedure TSettingsForm.UpdateFullscreenButtons;
begin
  if not Form1.FullscreenMode then
    BtnFullscreenOff.Color := $00606060
  else
    BtnFullscreenOff.Color := $00333333;

  if Form1.FullscreenMode then
    BtnFullscreenOn.Color := $00606060
  else
    BtnFullscreenOn.Color := $00333333;
end;

procedure TSettingsForm.BtnFullscreenClick(Sender: TObject);
var
  Ini: TIniFile;
begin
  Form1.FullscreenMode := (TPanel(Sender).Tag = 1);
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteBool('Appearance', 'Fullscreen', Form1.FullscreenMode);
  finally
    Ini.Free;
  end;
  UpdateFullscreenButtons;
end;

procedure TSettingsForm.UpdateMostUsedButtons;
begin
  if not Form1.ShowMostUsed then
    BtnMostUsedOff.Color := $00606060
  else
    BtnMostUsedOff.Color := $00333333;

  if Form1.ShowMostUsed then
    BtnMostUsedOn.Color := $00606060
  else
    BtnMostUsedOn.Color := $00333333;
end;

procedure TSettingsForm.BtnMostUsedClick(Sender: TObject);
var
  Ini: TIniFile;
begin
  Form1.ShowMostUsed := (TPanel(Sender).Tag = 1);
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteBool('Appearance', 'ShowMostUsed', Form1.ShowMostUsed);
  finally
    Ini.Free;
  end;
  UpdateMostUsedButtons;
  Form1.UpdateMostUsedPanel;
end;

procedure TSettingsForm.BtnRestoreDefaultsClick(Sender: TObject);
var
  Ini: TIniFile;
begin
  if MessageDlg('Restore Defaults',
    'Reset appearance settings to default?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;

  Form1.ViewMode := 0;
  Form1.BgColor := $00222222;
  Form1.TextColor := clWhite;
  Form1.Transparency := 0;
  Form1.MenuPosition := 0;
  Form1.MenuHeightPct := 100;
  Form1.MenuWidthPct := 50;
  Form1.FullscreenMode := False;
  Form1.ShowMostUsed := False;

  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Ini.WriteInteger('Appearance', 'ViewMode', Form1.ViewMode);
    Ini.WriteInteger('Appearance', 'BgColor', Integer(Form1.BgColor));
    Ini.WriteInteger('Appearance', 'TextColor', Integer(Form1.TextColor));
    Ini.WriteInteger('Appearance', 'Transparency', Form1.Transparency);
    Ini.WriteInteger('Appearance', 'Position', Form1.MenuPosition);
    Ini.WriteInteger('Appearance', 'HeightPct', Form1.MenuHeightPct);
    Ini.WriteInteger('Appearance', 'WidthPct', Form1.MenuWidthPct);
    Ini.WriteBool('Appearance', 'Fullscreen', Form1.FullscreenMode);
    Ini.WriteBool('Appearance', 'ShowMostUsed', Form1.ShowMostUsed);
  finally
    Ini.Free;
  end;

  TrackTransparency.Position := 0;
  LblTransparency.Caption := 'Transparency: 0%';
  TrackHeight.Position := 100;
  LblHeight.Caption := 'Menu Height: 100%';
  TrackWidth.Position := 50;
  LblWidth.Caption := 'Menu Width: 50%';

  UpdateModeButtons;
  UpdatePosButtons;
  UpdateFullscreenButtons;
  UpdateMostUsedButtons;

  Form1.ApplyViewMode(0);
  Form1.ApplyTheme;
  Form1.UpdateMostUsedPanel;
end;

{ Botones de barra inferior (Configuración / Energía / Archivos) }

procedure TForm1.BtnSettingsClick(Sender: TObject);
var
  CfgForm: TSettingsForm;
begin
  IsOpeningSettings := True;
  if FileBrowserForm <> nil then
    FileBrowserForm.CloseBrowser;
  Self.Hide;
  CfgForm := TSettingsForm.CreateNew(Self);
  try
    CfgForm.ShowModal;
  finally
    CfgForm.Free;
    IsOpeningSettings := False;
    Self.Show;
    Edit1.SetFocus;
  end;
end;

procedure TForm1.BtnPowerPaint(Sender: TObject);
var
  C: TCanvas;
  CX, CY: Integer;
begin
  C := BtnPower.Canvas;
  CX := BtnPower.Width div 2;
  CY := BtnPower.Height div 2;
  C.Pen.Color := TextColor;
  C.Pen.Width := 2;
  C.Brush.Style := bsClear;
  C.Arc(CX - 7, CY - 7, CX + 8, CY + 8, CX - 5, CY - 5, CX + 5, CY - 5);
  C.MoveTo(CX, CY - 8);
  C.LineTo(CX, CY - 1);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
end;

procedure TForm1.BtnPowerClick(Sender: TObject);
var
  PwrForm: TPowerForm;
  Res: TModalResult;
begin
  IsOpeningSettings := True;
  if FileBrowserForm <> nil then
    FileBrowserForm.CloseBrowser;
  Self.Hide;
  PwrForm := TPowerForm.CreateNew(Self);
  try
    Res := PwrForm.ShowModal;
  finally
    PwrForm.Free;
    IsOpeningSettings := False;
  end;

  if Res = mrOk then
    Application.Terminate
  else
  begin
    Self.Show;
    Edit1.SetFocus;
  end;
end;

{ TPowerForm - Ventana de opciones de energía }

constructor TPowerForm.CreateNew(AOwner: TComponent; Num: Integer = 0);
begin
  inherited CreateNew(AOwner, Num);
  Caption := 'Power';
  Width := 260;
  Height := 196;
  Position := poScreenCenter;
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu];
  ShowInTaskBar := stNever;
  Color := Form1.BgColor;
  Font.Color := Form1.TextColor;
  KeyPreview := True;
  OnKeyDown := @FormKeyDown;

  AlphaBlend := True;
  AlphaBlendValue := 15;

  FadeTimer := TTimer.Create(Self);
  FadeTimer.Interval := 16;
  FadeTimer.OnTimer := @FadeTimerTick;
  FadeTimer.Enabled := True;

  BtnShutdown := TPanel.Create(Self);
  BtnShutdown.Parent := Self;
  BtnShutdown.Left := 24;
  BtnShutdown.Top := 20;
  BtnShutdown.Width := 212;
  BtnShutdown.Height := 42;
  BtnShutdown.BevelOuter := bvNone;
  BtnShutdown.Color := AdjustShade(Form1.BgColor, 26);
  BtnShutdown.Font.Color := Form1.TextColor;
  BtnShutdown.Font.Size := 10;
  BtnShutdown.Font.Style := [fsBold];
  BtnShutdown.Caption := 'Shutdown';
  BtnShutdown.Tag := 0;
  BtnShutdown.Cursor := crHandPoint;
  BtnShutdown.OnClick := @BtnActionClick;

  BtnRestart := TPanel.Create(Self);
  BtnRestart.Parent := Self;
  BtnRestart.Left := 24;
  BtnRestart.Top := 74;
  BtnRestart.Width := 212;
  BtnRestart.Height := 42;
  BtnRestart.BevelOuter := bvNone;
  BtnRestart.Color := AdjustShade(Form1.BgColor, 26);
  BtnRestart.Font.Color := Form1.TextColor;
  BtnRestart.Font.Size := 10;
  BtnRestart.Font.Style := [fsBold];
  BtnRestart.Caption := 'Restart';
  BtnRestart.Tag := 1;
  BtnRestart.Cursor := crHandPoint;
  BtnRestart.OnClick := @BtnActionClick;

  BtnSuspend := TPanel.Create(Self);
  BtnSuspend.Parent := Self;
  BtnSuspend.Left := 24;
  BtnSuspend.Top := 128;
  BtnSuspend.Width := 212;
  BtnSuspend.Height := 42;
  BtnSuspend.BevelOuter := bvNone;
  BtnSuspend.Color := AdjustShade(Form1.BgColor, 26);
  BtnSuspend.Font.Color := Form1.TextColor;
  BtnSuspend.Font.Size := 10;
  BtnSuspend.Font.Style := [fsBold];
  BtnSuspend.Caption := 'Suspend';
  BtnSuspend.Tag := 2;
  BtnSuspend.Cursor := crHandPoint;
  BtnSuspend.OnClick := @BtnActionClick;
end;

procedure TPowerForm.FadeTimerTick(Sender: TObject);
begin
  if AlphaBlendValue < 240 then
    AlphaBlendValue := AlphaBlendValue + 15
  else
  begin
    AlphaBlendValue := 255;
    AlphaBlend := False;
    FadeTimer.Enabled := False;
  end;
end;

procedure TPowerForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    ModalResult := mrCancel;
end;

procedure TPowerForm.BtnActionClick(Sender: TObject);
var
  Cmd: string;
  Proc: TProcess;
begin
  case TPanel(Sender).Tag of
    0: Cmd := 'systemctl poweroff || loginctl poweroff';
    1: Cmd := 'systemctl reboot || loginctl reboot';
    2: Cmd := 'systemctl suspend || loginctl suspend';
  else
    Exit;
  end;

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := '/bin/sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('nohup sh -c "' + Cmd + '" >/dev/null 2>&1 &');
    Proc.Options := [poDetached];
    Proc.Execute;
  finally
    Proc.Free;
  end;

  ModalResult := mrOk;
end;

procedure TForm1.BtnFilesClick(Sender: TObject);
begin
  if FileBrowserForm = nil then
    FileBrowserForm := TFileBrowserForm.CreateNew(Self);

  if FileBrowserForm.IsOpen then
    FileBrowserForm.CloseBrowser
  else
  begin
    ShowTick := GetTickCount64;
    FileBrowserForm.OpenBrowser;
  end;
  Edit1.SetFocus;
end;

{ TFileBrowserForm - Explorador lateral de archivos }

constructor TFileBrowserForm.CreateNew(AOwner: TComponent; Num: Integer = 0);
begin
  inherited CreateNew(AOwner, Num);
  Position := poDesigned;
  BorderStyle := bsNone;
  FormStyle := fsSystemStayOnTop;
  ShowInTaskBar := stNever;
  PopupMode := pmExplicit;
  PopupParent := Form1;

  BrowserContainer := TPanel.Create(Self);
  BrowserContainer.Parent := Self;
  BrowserContainer.Align := alClient;
  BrowserContainer.BevelOuter := bvNone;
  BrowserContainer.BorderWidth := 6;

  HeaderPanel := TPanel.Create(Self);
  HeaderPanel.Parent := BrowserContainer;
  HeaderPanel.Align := alTop;
  HeaderPanel.Height := 30;
  HeaderPanel.BevelOuter := bvNone;
  HeaderPanel.BorderSpacing.Bottom := 4;

  BtnBack := TPanel.Create(HeaderPanel);
  BtnBack.Parent := HeaderPanel;
  BtnBack.Align := alLeft;
  BtnBack.Width := 28;
  BtnBack.BevelOuter := bvNone;
  BtnBack.Caption := '←';
  BtnBack.Font.Style := [fsBold];
  BtnBack.Cursor := crHandPoint;
  BtnBack.OnClick := @BtnBackClick;

  BtnCloseFiles := TPanel.Create(HeaderPanel);
  BtnCloseFiles.Parent := HeaderPanel;
  BtnCloseFiles.Align := alRight;
  BtnCloseFiles.Width := 28;
  BtnCloseFiles.BevelOuter := bvNone;
  BtnCloseFiles.Caption := '✕';
  BtnCloseFiles.Font.Style := [fsBold];
  BtnCloseFiles.Cursor := crHandPoint;
  BtnCloseFiles.OnClick := @BtnCloseClick;

  LblCurrentDir := TLabel.Create(HeaderPanel);
  LblCurrentDir.Parent := HeaderPanel;
  LblCurrentDir.Align := alClient;
  LblCurrentDir.Alignment := taCenter;
  LblCurrentDir.Layout := tlCenter;
  LblCurrentDir.Font.Size := 9;
  LblCurrentDir.Font.Style := [fsBold];

  FileListBox := TListBox.Create(Self);
  FileListBox.Parent := BrowserContainer;
  FileListBox.Align := alClient;
  FileListBox.BorderStyle := bsNone;
  FileListBox.Style := lbOwnerDrawFixed;
  FileListBox.ItemHeight := 28;
  FileListBox.OnDrawItem := @FileListBoxDrawItem;
  FileListBox.OnDblClick := @FileListBoxDblClick;
  FileListBox.OnKeyDown := @FileListBoxKeyDown;

  FadeTimer := TTimer.Create(Self);
  FadeTimer.Interval := 16;
  FadeTimer.Enabled := False;
  FadeTimer.OnTimer := @FadeTimerTick;

  LoadDirectory(GetEnvironmentVariable('HOME'));
end;

procedure TFileBrowserForm.OpenBrowser;
begin
  IsOpen := True;
  UpdatePlacementAndTheme;
  if not Form1.FullscreenMode then
    Show;
end;

procedure TFileBrowserForm.CloseBrowser;
begin
  IsOpen := False;
  Hide;
  if BrowserContainer.Parent = Form1 then
    BrowserContainer.Visible := False;
  Form1.ListBox1.BorderSpacing.Right := 0;
  Form1.ApplyViewMode(Form1.ViewMode);
end;

procedure TFileBrowserForm.UpdatePlacementAndTheme;
var
  Margin15Cm, SideW: Integer;
begin
  Color := Form1.BgColor;
  BrowserContainer.Color := Form1.BgColor;
  FileListBox.Color := Form1.BgColor;
  HeaderPanel.Color := AdjustShade(Form1.BgColor, 14);
  BtnBack.Color := AdjustShade(Form1.BgColor, 24);
  BtnCloseFiles.Color := AdjustShade(Form1.BgColor, 24);

  LblCurrentDir.Font.Color := Form1.TextColor;
  BtnBack.Font.Color := Form1.TextColor;
  BtnCloseFiles.Font.Color := Form1.TextColor;
  FileListBox.Font.Color := Form1.TextColor;

  if Form1.FullscreenMode then
  begin
    Hide;
    SideW := Round((4.8 / 2.54) * Screen.PixelsPerInch);
    if SideW > (Form1.Width div 3) then SideW := Form1.Width div 3;

    BrowserContainer.Visible := False;
    BrowserContainer.Parent := Form1;
    BrowserContainer.Align := alRight;
    BrowserContainer.Width := SideW;
    BrowserContainer.BorderSpacing.Left := 6;
    BrowserContainer.Visible := True;

    Form1.ListBox1.BorderSpacing.Right := 0;
    Form1.ApplyViewMode(Form1.ViewMode);
  end
  else
  begin
    if BrowserContainer.Parent <> Self then
    begin
      BrowserContainer.Visible := False;
      BrowserContainer.Parent := Self;
      BrowserContainer.Align := alClient;
      BrowserContainer.BorderSpacing.Left := 0;
      BrowserContainer.Visible := True;
    end;

    Form1.ListBox1.BorderSpacing.Right := 0;
    Margin15Cm := Round((1.5 / 2.54) * Screen.PixelsPerInch);
    Height := Form1.Height - (Margin15Cm * 2);
    if Height < 110 then
      Height := Form1.Height;
    Top := Form1.Top + ((Form1.Height - Height) div 2);
    Width := Round((4.2 / 2.54) * Screen.PixelsPerInch);

    if Form1.MenuPosition = 2 then
      Left := Form1.Left - Width
    else
      Left := Form1.Left + Form1.Width;

    if IsOpen and (not Visible) then
      Show;

    AlphaBlend := True;
    AlphaBlendValue := 15;
    FadeTimer.Enabled := True;
  end;

  FileListBox.Invalidate;
end;

procedure TFileBrowserForm.FadeTimerTick(Sender: TObject);
var
  TargetAlpha: Byte;
begin
  TargetAlpha := Form1.GetTargetAlpha;
  if AlphaBlendValue + 20 < TargetAlpha then
    AlphaBlendValue := AlphaBlendValue + 20
  else
  begin
    AlphaBlendValue := TargetAlpha;
    if Form1.Transparency = 0 then
      AlphaBlend := False;
    FadeTimer.Enabled := False;
  end;
end;

procedure TFileBrowserForm.LoadDirectory(const DirPath: string);
var
  CleanDir, FolderTitle: string;
  SR: TSearchRec;
  Dirs, Files: TStringList;
  I, N: Integer;
begin
  CleanDir := ExcludeTrailingPathDelimiter(DirPath);
  if CleanDir = '' then CleanDir := '/';
  CurrentDir := CleanDir;

  FolderTitle := ExtractFileName(CurrentDir);
  if FolderTitle = '' then FolderTitle := '/';
  LblCurrentDir.Caption := FolderTitle;

  Dirs := TStringList.Create;
  Files := TStringList.Create;
  try
    Dirs.Sorted := True;
    Files.Sorted := True;

    if FindFirst(IncludeTrailingPathDelimiter(CurrentDir) + '*', faAnyFile, SR) = 0 then
    begin
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        if (Length(SR.Name) > 0) and (SR.Name[1] = '.') then Continue;
        if (SR.Attr and faDirectory) <> 0 then
          Dirs.Add(SR.Name)
        else
          Files.Add(SR.Name);
      until FindNext(SR) <> 0;
      FindClose(SR);
    end;

    SetLength(Entries, 0);
    if CurrentDir <> '/' then
    begin
      SetLength(Entries, 1);
      Entries[0].Name := '..';
      Entries[0].FullPath := ExtractFileDir(CurrentDir);
      if Entries[0].FullPath = '' then Entries[0].FullPath := '/';
      Entries[0].IsDir := True;
    end;

    for I := 0 to Dirs.Count - 1 do
    begin
      N := Length(Entries);
      SetLength(Entries, N + 1);
      Entries[N].Name := Dirs[I];
      Entries[N].FullPath := IncludeTrailingPathDelimiter(CurrentDir) + Dirs[I];
      Entries[N].IsDir := True;
    end;

    for I := 0 to Files.Count - 1 do
    begin
      N := Length(Entries);
      SetLength(Entries, N + 1);
      Entries[N].Name := Files[I];
      Entries[N].FullPath := IncludeTrailingPathDelimiter(CurrentDir) + Files[I];
      Entries[N].IsDir := False;
    end;

    FileListBox.Items.BeginUpdate;
    try
      FileListBox.Clear;
      for I := 0 to High(Entries) do
        FileListBox.Items.Add(Entries[I].Name);
      if FileListBox.Items.Count > 0 then
        FileListBox.ItemIndex := 0;
    finally
      FileListBox.Items.EndUpdate;
    end;
  finally
    Dirs.Free;
    Files.Free;
  end;
end;

procedure TFileBrowserForm.OpenSelectedEntry;
var
  Idx: Integer;
  Proc: TProcess;
begin
  Idx := FileListBox.ItemIndex;
  if (Idx < 0) or (Idx > High(Entries)) then Exit;

  if Entries[Idx].IsDir then
    LoadDirectory(Entries[Idx].FullPath)
  else
  begin
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := '/bin/sh';
      Proc.Parameters.Add('-c');
      Proc.Parameters.Add('nohup xdg-open ' + QuotedStr(Entries[Idx].FullPath) + ' >/dev/null 2>&1 &');
      Proc.Options := [poDetached];
      Proc.Execute;
    finally
      Proc.Free;
    end;
    Sleep(120);
    Form1.HideLauncher;
  end;
end;

procedure TFileBrowserForm.BtnBackClick(Sender: TObject);
var
  ParentDir: string;
begin
  if CurrentDir = '/' then Exit;
  ParentDir := ExtractFileDir(CurrentDir);
  if ParentDir = '' then ParentDir := '/';
  LoadDirectory(ParentDir);
end;

procedure TFileBrowserForm.BtnCloseClick(Sender: TObject);
begin
  CloseBrowser;
  Form1.Edit1.SetFocus;
end;

procedure TFileBrowserForm.FileListBoxDblClick(Sender: TObject);
begin
  OpenSelectedEntry;
end;

procedure TFileBrowserForm.FileListBoxKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_RETURN:
      begin
        OpenSelectedEntry;
        Key := 0;
      end;
    VK_BACK:
      begin
        BtnBackClick(nil);
        Key := 0;
      end;
    VK_ESCAPE:
      Form1.HideLauncher;
  end;
end;

procedure TFileBrowserForm.FileListBoxDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  IconStr, DisplayTxt: string;
  TextY: Integer;
begin
  if (Index < 0) or (Index > High(Entries)) then Exit;

  if odSelected in State then
    FileListBox.Canvas.Brush.Color := AdjustShade(Form1.BgColor, 35)
  else
    FileListBox.Canvas.Brush.Color := Form1.BgColor;
  FileListBox.Canvas.FillRect(ARect);

  if Entries[Index].IsDir then
    IconStr := '▸'
  else
    IconStr := '·';

  FileListBox.Canvas.Brush.Style := bsClear;
  FileListBox.Canvas.Font.Color := Form1.TextColor;
  FileListBox.Canvas.Font.Size := 9;
  DisplayTxt := FitTextToWidth(FileListBox.Canvas, IconStr + ' ' + Entries[Index].Name, (ARect.Right - ARect.Left) - 10);
  TextY := ARect.Top + ((ARect.Bottom - ARect.Top - FileListBox.Canvas.TextHeight(DisplayTxt)) div 2);
  FileListBox.Canvas.TextOut(ARect.Left + 6, TextY, DisplayTxt);
end;


end.

