unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.ToolWin, Generics.Collections,
  Vcl.NumberBox, Vcl.Buttons;

type
  TCard = class
    Left: string;
    Right: string;
    Notes: TArray<string>;
  end;

  TGroup = class
    Name: string;
    Cards: TObjectList<TCard>;
    Groups: TObjectList<TGroup>;
    constructor Create;
    destructor Destroy; override;
  end;

  TButtonPanel = class(TPanel)
  private
    FButton: TSpeedButton;
  public
    constructor Create(AOwner: TComponent); override;
    property Button: TSpeedButton read FButton;
  end;

  TMainForm = class(TForm)
    PageControl: TPageControl;
    DataSheet: TTabSheet;
    Tree: TTreeView;
    ReviewSheet: TTabSheet;
    PromptPanel: TPanel;
    DataPanel: TPanel;
    ExpandBtn: TButton;
    CollapseBtn: TButton;
    GenerateSheet: TTabSheet;
    Memo: TMemo;
    InfoSheet: TTabSheet;
    InfoLabel: TLabel;
    ScrollBox: TScrollBox;
    GeneratePanel: TPanel;
    GenerateBtn: TButton;
    StartReviewBtn: TButton;
    SettingsSheet: TTabSheet;
    LeftRightGroup: TRadioGroup;
    procedure FormCreate(Sender: TObject);
    procedure ExpandBtnClick(Sender: TObject);
    procedure AnswerBtnClick(Sender: TObject);
    procedure CollapseBtnClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure GenerateBtnClick(Sender: TObject);
    procedure StartReviewBtnClick(Sender: TObject);
  private
    FFontSize: Integer;
    FGroups: TArray<TGroup>;
    FNodeToGroup: TDictionary<TTreeNode, TGroup>;
    FSelectedGroup: TGroup;
    FCorrectId: Integer;
    FRemainingIds: TArray<Integer>;
    FCorrectIndex: Integer;
    FPanels: TList<TButtonPanel>;
    procedure GoToSheet(Sheet: TTabSheet);
    procedure ReadMemo;
    procedure StartReview;
    procedure AskQuestion;
    procedure ClearVars;
    procedure AnswerBtn(i: Integer);
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

const
  NavigationCaption =
    'Control left / right to move from page to page. Control X to hide this';

constructor TGroup.Create;
begin
  Cards := TObjectList<TCard>.Create(True);
  Groups := TObjectList<TGroup>.Create(True);
end;

destructor TGroup.Destroy;
begin
  Cards.Free;
  Groups.Free;
  inherited;
end;

//------------------------------------------------------------------------------

constructor TButtonPanel.Create(AOwner: TComponent);
begin
  inherited;
  BevelOuter := bvNone;
  Caption := '';
  FButton := TSpeedButton.Create(Self);
  FButton.Parent := Self;
  FButton.Align := alClient;
  FButton.Flat := True;
end;

//------------------------------------------------------------------------------

procedure TMainForm.FormCreate(Sender: TObject);

  procedure AddPanel;
  var
    Panel: TButtonPanel;
  begin
    Panel := TButtonPanel.Create(Self);
    Panel.Parent := ReviewSheet;
    Panel.Button.Tag := FPanels.Count;
    Panel.Button.OnClick := AnswerBtnClick;
    Panel.ParentBackground := False;
    Panel.Color := clGradientActiveCaption;
    Panel.Font.Size := FFontSize;
    Panel.Align := alBottom;
    Panel.AlignWithMargins := True;
    Panel.Height := 100;
    FPanels.Add(Panel);
  end;

var
  i: Integer;
begin
  Randomize;
  FFontSize := 14;
//  KeyPreview := True;
  PromptPanel.Font.Size := FFontSize;
  FPanels := TList<TButtonPanel>.Create;
  for i := 0 to 3 do
    AddPanel;
  GoToSheet(GenerateSheet);
end;

procedure TMainForm.ReadMemo;

  procedure AddToTree(
    Tree: TTreeView;
    ParentNode: TTreeNode;
    Group: TGroup);
  var
    Card: TCard;
    Left: string;
    Right: string;
    Subgroup: TGroup;
    Node: TTreeNode;
  begin
    Node := Tree.Items.AddChild(ParentNode, Group.Name);
    FNodeToGroup.Add(Node, Group);
    for Card in Group.Cards do begin
      Left := Card.Left;
      Right := Card.Right;
      Tree.Items.AddChild(Node, Left + ' - ' + Right);
    end;
    for Subgroup in Group.Groups do
      AddToTree(Tree, Node, Subgroup);
  end;

const
  TabStr = '    ';
var
  Line: string;
  Group: TGroup;
  Card: TCard;
  Pair: TArray<string>;
  Subgroup: TGroup;
  NewGroup: Boolean;
  Root: TTreeNode;
begin
  FGroups := [];
  NewGroup := False;
  for Line in Memo.Lines do begin
    if Line = '' then
      Continue
    else if Line = '***' then
      Break
    else if Line[1] = '*' then begin
      Group := TGroup.Create;
      Group.Name := Copy(Line, 2, Line.Length);
      FGroups := FGroups + [Group];
      NewGroup := True;
    end else if Line.Contains(' - ') then begin
      Card := TCard.Create;
      Pair := Line.Split([' - ']);
      Card.Left := Pair[0];

      if Copy(Card.Left, 1, 4) = TabStr then
        Card.Left := Copy(Card.Left, 5, Line.Length);

      Card.Right := Pair[1];
      if NewGroup
      and Assigned(Group) then
        Group.Cards.Add(Card)
      else if Assigned(Subgroup) then
        Subgroup.Cards.Add(Card);
    end else if (Copy(Line, 1, 4) = TabStr)
    and Assigned(Card) then begin
      Card.Notes := Card.Notes + [Copy(Line, 5, Line.Length)];
    end else if (Line[1] = '(') and (Line[Line.Length] = ')') then begin
      Subgroup := TGroup.Create;
      Subgroup.Name := Copy(Line, 2, Line.Length - 2);
      Group.Groups.Add(Subgroup);
      NewGroup := False;
    end;
  end;
  Memo.Lines.Clear;

  Tree.Items.Clear;
  Root := Tree.Items.Add(nil, 'Info');
  FNodeToGroup := TDictionary<TTreeNode, TGroup>.Create;
  for Group in FGroups do
    AddToTree(Tree, Root, Group);
  Root.Expanded := True;
  GoToSheet(DataSheet);
end;

procedure TMainForm.ExpandBtnClick(Sender: TObject);
begin
  Tree.FullExpand;
end;

procedure TMainForm.CollapseBtnClick(Sender: TObject);
begin
  Tree.FullCollapse;
end;

procedure TMainForm.StartReview;

  procedure AddAllCards(Source, Destination: TGroup);
  var
    Group: TGroup;
  begin
    Destination.Cards.AddRange(Source.Cards);
    for Group in Source.Groups do
      AddAllCards(Group, Destination);
  end;

var
  i: Integer;
  Group: TGroup;
  Node: TTreeNode;
begin
  FSelectedGroup := TGroup.Create;

  for i := 0 to Tree.SelectionCount - 1 do begin
    Node := Tree.Selections[i];
    Group := FNodeToGroup[Node];
    AddAllCards(Group, FSelectedGroup);
  end;

  FRemainingIds := [];
  SetLength(FRemainingIds, FSelectedGroup.Cards.Count);
  for i := 1 to FSelectedGroup.Cards.Count - 1 do
    FRemainingIds[i] := i;

  GoToSheet(ReviewSheet);
  AskQuestion;
end;

procedure TMainForm.AskQuestion;
var
  a: Integer;
  i: Integer;
  IdCount: Integer;
  TakenIds: THashSet<Integer>;
  WrongId: Integer;
begin
  if Length(FRemainingIds) = 0 then begin
    ClearVars;
    StartReview;
    Exit;
  end;

  a := Random(Length(FRemainingIds) - 1);
  FCorrectId := FRemainingIds[a];
  Delete(FRemainingIds, a, 1);
  FCorrectIndex := Random(3);

  if LeftRightGroup.ItemIndex = 0 then begin
    PromptPanel.Caption := FSelectedGroup.Cards[FCorrectId].Left;
    FPanels[FCorrectIndex].Button.Caption := FSelectedGroup.Cards[FCorrectId].Right;
  end else begin
    PromptPanel.Caption := FSelectedGroup.Cards[FCorrectId].Right;
    FPanels[FCorrectIndex].Button.Caption := FSelectedGroup.Cards[FCorrectId].Left;
  end;

  IdCount := (FSelectedGroup.Cards.Count);

  TakenIds := THashSet<Integer>.Create;
  try
    TakenIds.Add(FCorrectId);
    for i := 0 to FPanels.Count - 1 do begin
      if i <> FCorrectIndex then begin
        repeat
          WrongId := Random(IdCount);
        until not TakenIds.Contains(WrongId);
        TakenIds.Add(WrongId);

        if LeftRightGroup.ItemIndex = 0 then
          FPanels[i].Button.Caption := FSelectedGroup.Cards[WrongId].Right
        else
          FPanels[i].Button.Caption := FSelectedGroup.Cards[WrongId].Left;
      end;
    end;
  finally
    TakenIds.Free;
  end;
end;

procedure TMainForm.AnswerBtn(i: Integer);
begin
  if i = FCorrectIndex then begin
    ShowMessage('Right!'#13#10#13#10'Enter to hide this');
    AskQuestion;
  end;
end;

procedure TMainForm.AnswerBtnClick(Sender: TObject);
begin
  AnswerBtn((Sender as TSpeedButton).Tag);
end;

procedure TMainForm.ClearVars;
begin
  FSelectedGroup := Default(TGroup);
  FCorrectId := 0;
  FRemainingIds := [];
  FCorrectIndex := 0;
end;

procedure TMainForm.GoToSheet(Sheet: TTabSheet);
begin
  PageControl.ActivePage := Sheet;
end;

procedure TMainForm.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  if PageControl.ActivePage = InfoSheet then begin
    ScrollBox.VertScrollBar.Position :=
      ScrollBox.VertScrollBar.Position - WheelDelta;
    Handled := True;
  end;
end;

procedure TMainForm.GenerateBtnClick(Sender: TObject);
begin
  ReadMemo;
end;

procedure TMainForm.StartReviewBtnClick(Sender: TObject);
begin
  StartReview;
end;

procedure TMainForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if PageControl.ActivePage = ReviewSheet then begin
    if Char(Key) = '1' then
      AnswerBtn(0)
    else if Char(Key) = '2' then
      AnswerBtn(1)
    else if Char(Key) = '3' then
      AnswerBtn(2)
    else if Char(Key) = '4' then
      AnswerBtn(3);
  end;
end;

{

*to do

have a setting for showing 'right' or 'left' side of card
  when this value is changed, the test needs to restart
have a setting for looping infinitely or not
make it possible to practice entering verb forms
control left right doesn't work as expected
when re- entering data, end current quiz
display card notes
handle picking the right answer / wrong answer
FGroups - should be ObjectList
make it possible to paste in OR use a txt file
make it possible to quit halfway through a quiz
store which words often get answered wrong

}

end.
