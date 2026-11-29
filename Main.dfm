object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'Review'
  ClientHeight = 504
  ClientWidth = 796
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  WindowState = wsMaximized
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  OnMouseWheel = FormMouseWheel
  TextHeight = 15
  object PageControl: TPageControl
    Left = 0
    Top = 0
    Width = 796
    Height = 504
    ActivePage = SettingsSheet
    Align = alClient
    TabOrder = 0
    object SettingsSheet: TTabSheet
      Caption = 'Settings'
      ImageIndex = 4
      object LeftRightGroup: TRadioGroup
        Left = 0
        Top = 0
        Width = 788
        Height = 60
        Align = alTop
        Caption = 'Prompt ...'
        ItemIndex = 0
        Items.Strings = (
          #39'Left'#39' side of card'
          #39'Right'#39' side of card')
        TabOrder = 0
      end
    end
    object InfoSheet: TTabSheet
      Caption = 'Info'
      ImageIndex = 3
      object ScrollBox: TScrollBox
        Left = 0
        Top = 0
        Width = 788
        Height = 474
        Align = alClient
        TabOrder = 0
        ExplicitHeight = 444
        object InfoLabel: TLabel
          Left = 10
          Top = 10
          Width = 237
          Height = 510
          Caption = 
            'Formatted notes have the following:'#13#10'Groups marked with *'#13#10'Subgr' +
            'oups marked with ()'#13#10'Info separated by -'#13#10'Unrelated info below *' +
            '**'#13#10'Notes for info indented'#13#10'Notes with - become useable cards'#13#10 +
            'See the following:'#13#10#13#10'*Verbs'#13#10#13#10'essen - eat'#13#10'fressen - devour'#13#10#13 +
            #10'*Nouns'#13#10#13#10'(der)'#13#10#13#10'Baum - Tree'#13#10'    Birnbaum - Pear Tree'#13#10#13#10'(di' +
            'e)'#13#10#13#10'Katze - Cat'#13#10'    Meine Katze ist s'#252#223#13#10#13#10'*Misc'#13#10#13#10'Eher schl' +
            'echt als recht - More bad than good'#13#10#13#10'***'#13#10#13#10'Other info'#13#10'Boris ' +
            'Pistorius (SPD)'
        end
      end
    end
    object GenerateSheet: TTabSheet
      Caption = 'Generate'
      ImageIndex = 2
      object Memo: TMemo
        Left = 0
        Top = 30
        Width = 788
        Height = 444
        Align = alClient
        ScrollBars = ssVertical
        TabOrder = 0
        ExplicitTop = 0
      end
      object GeneratePanel: TPanel
        Left = 0
        Top = 0
        Width = 788
        Height = 30
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        object GenerateBtn: TButton
          Left = 10
          Top = 0
          Width = 75
          Height = 25
          Caption = '&Go'
          TabOrder = 0
          OnClick = GenerateBtnClick
        end
      end
    end
    object DataSheet: TTabSheet
      Caption = 'Data'
      ImageIndex = 1
      object Tree: TTreeView
        AlignWithMargins = True
        Left = 3
        Top = 43
        Width = 782
        Height = 428
        Align = alClient
        BorderStyle = bsNone
        Indent = 19
        MultiSelect = True
        ReadOnly = True
        TabOrder = 0
        ExplicitHeight = 398
      end
      object DataPanel: TPanel
        Left = 0
        Top = 0
        Width = 788
        Height = 40
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        object ExpandBtn: TButton
          Left = 10
          Top = 5
          Width = 75
          Height = 25
          Caption = '&Expand'
          TabOrder = 0
          OnClick = ExpandBtnClick
        end
        object CollapseBtn: TButton
          Left = 95
          Top = 5
          Width = 75
          Height = 25
          Caption = '&Collapse'
          TabOrder = 1
          OnClick = CollapseBtnClick
        end
        object StartReviewBtn: TButton
          Left = 180
          Top = 5
          Width = 75
          Height = 25
          Caption = '&Go'
          TabOrder = 2
          OnClick = StartReviewBtnClick
        end
      end
    end
    object ReviewSheet: TTabSheet
      Caption = 'Review'
      ImageIndex = 2
      object PromptPanel: TPanel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 782
        Height = 468
        Align = alClient
        BevelOuter = bvNone
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -24
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        TabOrder = 0
        ExplicitHeight = 438
      end
    end
  end
end
