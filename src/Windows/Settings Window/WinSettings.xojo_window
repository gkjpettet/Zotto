#tag DesktopWindow
Begin DesktopWindow WinSettings Implements NotificationListener
   Backdrop        =   0
   BackgroundColor =   &cFFFFFF
   Composite       =   False
   DefaultLocation =   2
   FullScreen      =   False
   HasBackgroundColor=   False
   HasCloseButton  =   True
   HasFullScreenButton=   False
   HasMaximizeButton=   True
   HasMinimizeButton=   True
   HasTitleBar     =   True
   Height          =   590
   ImplicitInstance=   True
   MacProcID       =   0
   MaximumHeight   =   32000
   MaximumWidth    =   32000
   MenuBar         =   341952511
   MenuBarVisible  =   False
   MinimumHeight   =   64
   MinimumWidth    =   700
   Resizeable      =   True
   Title           =   "Settings"
   Type            =   0
   Visible         =   True
   Width           =   700
   Begin SettingsToolbar MyToolbar
      Enabled         =   True
      Index           =   -2147483648
      LockedInPosition=   False
      Scope           =   0
      TabPanelIndex   =   0
      Visible         =   True
   End
   Begin DesktopPagePanel Panel
      AllowAutoDeactivate=   True
      Enabled         =   True
      Height          =   590
      Index           =   -2147483648
      Left            =   -1
      LockBottom      =   True
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   True
      LockTop         =   True
      PanelCount      =   5
      Panels          =   ""
      Scope           =   0
      SelectedPanelIndex=   0
      TabIndex        =   0
      TabPanelIndex   =   0
      TabStop         =   False
      Tooltip         =   ""
      Top             =   0
      Transparent     =   False
      Value           =   0
      Visible         =   True
      Width           =   701
      Begin DesktopCheckBox CheckBoxExpandThinking
         AllowAutoDeactivate=   True
         Bold            =   False
         Caption         =   "Expand thinking blocks by default"
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         TabIndex        =   1
         TabPanelIndex   =   1
         TabStop         =   True
         Tooltip         =   "When enabled, thinking blocks in new conversations will be expanded by default."
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Value           =   False
         Visible         =   True
         VisualState     =   0
         Width           =   280
      End
      Begin DesktopCheckBox CheckBoxExpandToolCalls
         AllowAutoDeactivate=   True
         Bold            =   False
         Caption         =   "Expand tool calls by default"
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         TabIndex        =   2
         TabPanelIndex   =   1
         TabStop         =   True
         Tooltip         =   "When enabled, tool call blocks in new conversations will be expanded by default."
         Top             =   46
         Transparent     =   False
         Underline       =   False
         Value           =   False
         Visible         =   True
         VisualState     =   0
         Width           =   280
      End
      Begin DesktopCheckBox CheckBoxAutoCompact
         AllowAutoDeactivate=   True
         Bold            =   False
         Caption         =   "Automatically compact conversations"
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         TabIndex        =   3
         TabPanelIndex   =   1
         TabStop         =   True
         Tooltip         =   "When enabled, conversations will be automatically compacted when context usage exceeds the threshold."
         Top             =   72
         Transparent     =   False
         Underline       =   False
         Value           =   False
         Visible         =   True
         VisualState     =   0
         Width           =   300
      End
      Begin DesktopLabel LabelCompactThreshold
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   41
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   4
         TabPanelIndex   =   1
         TabStop         =   True
         Text            =   "Compact at"
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   98
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopTextField TextFieldCompactThreshold
         AllowAutoDeactivate=   True
         AllowFocusRing  =   True
         AllowSpellChecking=   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         Height          =   22
         Hint            =   ""
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   121
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         MaximumCharactersAllowed=   2
         Password        =   False
         ReadOnly        =   False
         Scope           =   2
         TabIndex        =   5
         TabPanelIndex   =   1
         TabStop         =   True
         Text            =   "80"
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   "Context usage percentage (25-99) at which to compact conversations. Must be at least 25%."
         Top             =   96
         Transparent     =   False
         Underline       =   False
         ValidationMask  =   ""
         Visible         =   True
         Width           =   40
      End
      Begin DesktopLabel LabelCompactPercent
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   165
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   6
         TabPanelIndex   =   1
         TabStop         =   True
         Text            =   "% context usage"
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   98
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   120
      End
      Begin DesktopLabel LabelSystemPrompt
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   0
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   "System Prompt:"
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   200
      End
      Begin DesktopTextArea TextAreaSystemPrompt
         AllowAutoDeactivate=   True
         AllowFocusRing  =   True
         AllowSpellChecking=   False
         AllowStyledText =   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         HasHorizontalScrollbar=   False
         HasVerticalScrollbar=   True
         Height          =   139
         HideSelection   =   True
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LineHeight      =   0.0
         LineSpacing     =   1.0
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         MaximumCharactersAllowed=   0
         Multiline       =   True
         ReadOnly        =   False
         Scope           =   2
         TabIndex        =   1
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   74
         Transparent     =   False
         Underline       =   False
         UnicodeMode     =   1
         ValidationMask  =   ""
         Visible         =   True
         Width           =   661
      End
      Begin DesktopLabel LabelApiVersion
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   348
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   2
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   "API Version:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   279
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   120
      End
      Begin DesktopPopupMenu PopupApiVersion
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         InitialValue    =   ""
         Italic          =   False
         Left            =   480
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Scope           =   2
         SelectedRowIndex=   -1
         TabIndex        =   3
         TabPanelIndex   =   4
         TabStop         =   True
         Tooltip         =   "Controls which Xojo API version the LLM should use when generating code."
         Top             =   279
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   200
      End
      Begin DesktopLabel LabelCommentStyle
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   4
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   "Comment Style:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   247
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   120
      End
      Begin DesktopPopupMenu PopupCommentStyle
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         InitialValue    =   ""
         Italic          =   False
         Left            =   151
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         SelectedRowIndex=   -1
         TabIndex        =   5
         TabPanelIndex   =   4
         TabStop         =   True
         Tooltip         =   "Controls the comment style the LLM should use when generating code."
         Top             =   247
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   200
      End
      Begin DesktopLabel LabelMethodDocs
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   6
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   "Method Docs:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   279
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   120
      End
      Begin DesktopPopupMenu PopupMethodDocs
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         InitialValue    =   ""
         Italic          =   False
         Left            =   151
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         SelectedRowIndex=   -1
         TabIndex        =   7
         TabPanelIndex   =   4
         TabStop         =   True
         Tooltip         =   "Controls how the LLM should document methods."
         Top             =   279
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   200
      End
      Begin DesktopLabel LabelCustomInstructions
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   8
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   "Custom Instructions:"
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   311
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   200
      End
      Begin DesktopTextArea TextAreaCustomInstructions
         AllowAutoDeactivate=   True
         AllowFocusRing  =   True
         AllowSpellChecking=   False
         AllowStyledText =   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         HasHorizontalScrollbar=   False
         HasVerticalScrollbar=   True
         Height          =   205
         HideSelection   =   True
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LineHeight      =   0.0
         LineSpacing     =   1.0
         LockBottom      =   True
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         MaximumCharactersAllowed=   0
         Multiline       =   True
         ReadOnly        =   False
         Scope           =   2
         TabIndex        =   9
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   365
         Transparent     =   False
         Underline       =   False
         UnicodeMode     =   1
         ValidationMask  =   ""
         Visible         =   True
         Width           =   661
      End
      Begin DesktopTextField APIKey
         AllowAutoDeactivate=   True
         AllowFocusRing  =   True
         AllowSpellChecking=   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         Height          =   22
         Hint            =   ""
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   360
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MaximumCharactersAllowed=   0
         Password        =   False
         ReadOnly        =   False
         Scope           =   2
         TabIndex        =   1
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         ValidationMask  =   ""
         Visible         =   True
         Width           =   320
      End
      Begin DesktopLabel LabelAPIKey
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   259
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   3
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   "API Key:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   22
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin ProvidersListBox MyProviders
         AllowAutoDeactivate=   True
         AllowAutoHideScrollbars=   True
         AllowExpandableRows=   False
         AllowFocusRing  =   False
         AllowResizableColumns=   False
         AllowRowDragging=   False
         AllowRowReordering=   False
         Bold            =   False
         ColumnCount     =   1
         ColumnWidths    =   ""
         DefaultRowHeight=   30
         DropIndicatorVisible=   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         GridLineStyle   =   1
         HasBorder       =   True
         HasHeader       =   False
         HasHorizontalScrollbar=   False
         HasVerticalScrollbar=   True
         HeadingIndex    =   -1
         Height          =   210
         Index           =   -2147483648
         InitialParent   =   "Panel"
         InitialValue    =   ""
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         RequiresSelection=   True
         RowSelectionType=   0
         Scope           =   2
         TabIndex        =   3
         TabPanelIndex   =   2
         TabStop         =   True
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   228
         _ScrollOffset   =   0
         _ScrollWidth    =   -1
      End
      Begin DesktopTextField Endpoint
         AllowAutoDeactivate=   True
         AllowFocusRing  =   True
         AllowSpellChecking=   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         Height          =   22
         Hint            =   ""
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   360
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MaximumCharactersAllowed=   0
         Password        =   False
         ReadOnly        =   False
         Scope           =   2
         TabIndex        =   2
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   53
         Transparent     =   False
         Underline       =   False
         ValidationMask  =   ""
         Visible         =   True
         Width           =   320
      End
      Begin DesktopLabel LabelEndpoint
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   259
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   6
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   "Endpoint:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   55
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopPopupMenu PopupModels
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         InitialValue    =   ""
         Italic          =   False
         Left            =   360
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Scope           =   2
         SelectedRowIndex=   -1
         TabIndex        =   7
         TabPanelIndex   =   2
         TabStop         =   True
         Tooltip         =   ""
         Top             =   87
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   228
      End
      Begin DesktopLabel LabelModel
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   259
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   8
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   "Model:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   87
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopButton ButtonRefreshModels
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Refresh"
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   600
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   0
         TabPanelIndex   =   2
         TabStop         =   True
         Tooltip         =   ""
         Top             =   87
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopLabel LabelMaxContextLength
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   259
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   30
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   "Max Context:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   120
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   89
      End
      Begin DesktopTextField MaxContextLengthField
         AllowAutoDeactivate=   True
         AllowFocusRing  =   True
         AllowSpellChecking=   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         Height          =   22
         Hint            =   "Model maximum"
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   360
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MaximumCharactersAllowed=   0
         Password        =   False
         ReadOnly        =   False
         Scope           =   2
         TabIndex        =   31
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   "Maximum context length in tokens. Leave empty to use the model default."
         Top             =   118
         Transparent     =   False
         Underline       =   False
         ValidationMask  =   ""
         Visible         =   True
         Width           =   320
      End
      Begin DesktopCheckBox CheckBoxDefaultProvider
         AllowAutoDeactivate=   True
         Bold            =   False
         Caption         =   "Set this model/provider combination as default"
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   351
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Scope           =   2
         TabIndex        =   10
         TabPanelIndex   =   2
         TabStop         =   True
         Tooltip         =   ""
         Top             =   152
         Transparent     =   False
         Underline       =   False
         Value           =   False
         Visible         =   True
         VisualState     =   0
         Width           =   329
      End
      Begin DesktopButton Button1
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Add"
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   207
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   11
         TabPanelIndex   =   2
         TabStop         =   True
         Tooltip         =   ""
         Top             =   242
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   58
      End
      Begin DesktopButton Button2
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Remove"
         Default         =   False
         Enabled         =   False
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   110
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   12
         TabPanelIndex   =   2
         TabStop         =   True
         Tooltip         =   ""
         Top             =   242
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   85
      End
      Begin ToolsListbox MyTools
         AllowAutoDeactivate=   True
         AllowAutoHideScrollbars=   True
         AllowExpandableRows=   True
         AllowFocusRing  =   False
         AllowResizableColumns=   False
         AllowRowDragging=   False
         AllowRowReordering=   False
         Bold            =   False
         ColumnCount     =   1
         ColumnWidths    =   ""
         DefaultRowHeight=   30
         DropIndicatorVisible=   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         GridLineStyle   =   1
         HasBorder       =   True
         HasHeader       =   False
         HasHorizontalScrollbar=   False
         HasVerticalScrollbar=   True
         HeadingIndex    =   -1
         Height          =   518
         Index           =   -2147483648
         InitialParent   =   "Panel"
         InitialValue    =   ""
         Italic          =   False
         Left            =   19
         LockBottom      =   True
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         RequiresSelection=   False
         RowSelectionType=   0
         Scope           =   2
         TabIndex        =   0
         TabPanelIndex   =   3
         TabStop         =   True
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   246
         _ScrollOffset   =   0
         _ScrollWidth    =   -1
      End
      Begin DesktopButton ButtonAddTool
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Add..."
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   185
         LockBottom      =   True
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   False
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   1
         TabPanelIndex   =   3
         TabStop         =   True
         Tooltip         =   ""
         Top             =   550
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopButton ButtonEditTool
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Edit..."
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   93
         LockBottom      =   True
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   False
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   2
         TabPanelIndex   =   3
         TabStop         =   True
         Tooltip         =   ""
         Top             =   550
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopLabel LabelDescription
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   277
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         Multiline       =   False
         Scope           =   0
         Selectable      =   False
         TabIndex        =   3
         TabPanelIndex   =   3
         TabStop         =   True
         Text            =   "Description"
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   403
      End
      Begin DesktopTextArea ToolDescription
         AllowAutoDeactivate=   True
         AllowFocusRing  =   True
         AllowSpellChecking=   False
         AllowStyledText =   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         HasHorizontalScrollbar=   False
         HasVerticalScrollbar=   True
         Height          =   496
         HideSelection   =   True
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   277
         LineHeight      =   0.0
         LineSpacing     =   1.0
         LockBottom      =   True
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         MaximumCharactersAllowed=   0
         Multiline       =   True
         ReadOnly        =   True
         Scope           =   0
         TabIndex        =   4
         TabPanelIndex   =   3
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   74
         Transparent     =   False
         Underline       =   False
         UnicodeMode     =   1
         ValidationMask  =   ""
         Visible         =   True
         Width           =   403
      End
      Begin DesktopLabel LabelSystemPromptExplanation
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "SmallSystem"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   10
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   "The opening line(s) that define the LLM's role and identity. This is the first thing the model sees."
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   42
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   661
      End
      Begin DesktopLabel LabelCustomInstructionsExplanation
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "SmallSystem"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   11
         TabPanelIndex   =   4
         TabStop         =   True
         Text            =   "Additional instructions to include in the system prompt. These are appended to the generated prompt."
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   333
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   661
      End
      Begin DesktopLabel LabelDescriptionExplanation
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "SmallSystem"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   277
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   5
         TabPanelIndex   =   3
         TabStop         =   True
         Text            =   "This is the description the model sees. It explains how to use the tool."
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   42
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   403
      End
      Begin DesktopTabPanel TabPanelAppearance
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   486
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   True
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         Panels          =   ""
         Scope           =   2
         SmallTabs       =   False
         TabDefinition   =   "Theme Colours\rSyntax Highlighting\rFonts"
         TabIndex        =   1
         TabPanelIndex   =   5
         TabStop         =   True
         Tooltip         =   ""
         Top             =   84
         Transparent     =   False
         Underline       =   False
         Value           =   1
         Visible         =   True
         Width           =   661
         Begin AppearanceColourListbox ColourListboxTheme
            AllowAutoDeactivate=   True
            AllowAutoHideScrollbars=   True
            AllowExpandableRows=   False
            AllowFocusRing  =   True
            AllowResizableColumns=   False
            AllowRowDragging=   False
            AllowRowReordering=   False
            Bold            =   False
            ColumnCount     =   2
            ColumnWidths    =   "*, 100"
            DefaultRowHeight=   30
            DropIndicatorVisible=   False
            Enabled         =   True
            FontName        =   "System"
            FontSize        =   0.0
            FontUnit        =   0
            GridLineStyle   =   0
            HasBorder       =   True
            HasHeader       =   False
            HasHorizontalScrollbar=   False
            HasVerticalScrollbar=   True
            HeadingIndex    =   -1
            Height          =   428
            Index           =   -2147483648
            InitialParent   =   "TabPanelAppearance"
            InitialValue    =   ""
            Italic          =   False
            Left            =   39
            LockBottom      =   True
            LockedInPosition=   False
            LockLeft        =   True
            LockRight       =   True
            LockTop         =   True
            RequiresSelection=   False
            RowSelectionType=   0
            Scope           =   2
            TabIndex        =   0
            TabPanelIndex   =   1
            TabStop         =   True
            Tooltip         =   ""
            Top             =   122
            Transparent     =   False
            Underline       =   False
            Visible         =   True
            Width           =   621
            _ScrollOffset   =   0
            _ScrollWidth    =   -1
         End
         Begin AppearanceColourListbox ColourListboxSyntax
            AllowAutoDeactivate=   True
            AllowAutoHideScrollbars=   True
            AllowExpandableRows=   False
            AllowFocusRing  =   True
            AllowResizableColumns=   False
            AllowRowDragging=   False
            AllowRowReordering=   False
            Bold            =   False
            ColumnCount     =   2
            ColumnWidths    =   "*, 100"
            DefaultRowHeight=   30
            DropIndicatorVisible=   False
            Enabled         =   True
            FontName        =   "System"
            FontSize        =   0.0
            FontUnit        =   0
            GridLineStyle   =   0
            HasBorder       =   True
            HasHeader       =   False
            HasHorizontalScrollbar=   False
            HasVerticalScrollbar=   True
            HeadingIndex    =   -1
            Height          =   428
            Index           =   -2147483648
            InitialParent   =   "TabPanelAppearance"
            InitialValue    =   ""
            Italic          =   False
            Left            =   39
            LockBottom      =   True
            LockedInPosition=   False
            LockLeft        =   True
            LockRight       =   True
            LockTop         =   True
            RequiresSelection=   False
            RowSelectionType=   0
            Scope           =   2
            TabIndex        =   0
            TabPanelIndex   =   2
            TabStop         =   True
            Tooltip         =   ""
            Top             =   122
            Transparent     =   False
            Underline       =   False
            Visible         =   True
            Width           =   621
            _ScrollOffset   =   0
            _ScrollWidth    =   -1
         End
         Begin AppearanceFontListbox FontsListbox
            AllowAutoDeactivate=   True
            AllowAutoHideScrollbars=   True
            AllowExpandableRows=   False
            AllowFocusRing  =   True
            AllowResizableColumns=   False
            AllowRowDragging=   False
            AllowRowReordering=   False
            Bold            =   False
            ColumnCount     =   3
            ColumnWidths    =   "140, *, 80"
            DefaultRowHeight=   -1
            DropIndicatorVisible=   False
            Enabled         =   True
            FontName        =   "System"
            FontSize        =   0.0
            FontUnit        =   0
            GridLineStyle   =   0
            HasBorder       =   True
            HasHeader       =   True
            HasHorizontalScrollbar=   False
            HasVerticalScrollbar=   True
            HeadingIndex    =   -1
            Height          =   428
            Index           =   -2147483648
            InitialParent   =   "TabPanelAppearance"
            InitialValue    =   "Class	Font Name	Font Size"
            Italic          =   False
            Left            =   39
            LockBottom      =   True
            LockedInPosition=   False
            LockLeft        =   True
            LockRight       =   True
            LockTop         =   True
            RequiresSelection=   False
            RowSelectionType=   0
            Scope           =   0
            TabIndex        =   0
            TabPanelIndex   =   3
            TabStop         =   True
            Tooltip         =   ""
            Top             =   122
            Transparent     =   False
            Underline       =   False
            Visible         =   True
            Width           =   621
            _ScrollOffset   =   0
            _ScrollWidth    =   -1
         End
      End
      Begin DesktopPopupMenu PopupMenuTheme
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         InitialValue    =   ""
         Italic          =   False
         Left            =   107
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         SelectedRowIndex=   -1
         TabIndex        =   2
         TabPanelIndex   =   5
         TabStop         =   True
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   205
      End
      Begin DesktopLabel LabelTheme
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   2
         Selectable      =   False
         TabIndex        =   3
         TabPanelIndex   =   5
         TabStop         =   True
         Text            =   "Theme:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   76
      End
      Begin DesktopButton ButtonRestoreDefaults
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Restore"
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   324
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   6
         TabPanelIndex   =   5
         TabStop         =   True
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopButton ButtonDeleteTheme
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Delete"
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   600
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   7
         TabPanelIndex   =   5
         TabStop         =   True
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopButton ButtonExportTheme
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Export..."
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   508
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   8
         TabPanelIndex   =   5
         TabStop         =   True
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopButton ButtonImportTheme
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Import..."
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   416
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   2
         TabIndex        =   9
         TabPanelIndex   =   5
         TabStop         =   True
         Tooltip         =   ""
         Top             =   20
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopCheckBox CheckBoxAutomaticallySwitchAppearance
         AllowAutoDeactivate=   True
         Bold            =   False
         Caption         =   "Automatically change theme based on system appearance"
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         TabIndex        =   10
         TabPanelIndex   =   5
         TabStop         =   True
         Tooltip         =   ""
         Top             =   52
         Transparent     =   False
         Underline       =   False
         Value           =   False
         Visible         =   True
         VisualState     =   0
         Width           =   661
      End
      Begin DesktopLabel LabelModelCapabilities
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "SmallSystem"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   40
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   351
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         Multiline       =   True
         Scope           =   0
         Selectable      =   False
         TabIndex        =   13
         TabPanelIndex   =   2
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   176
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   329
      End
      Begin DesktopButton ButtonRestoreDefaultSystemPrompt
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Restore Default"
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   545
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   0
         TabIndex        =   12
         TabPanelIndex   =   4
         TabStop         =   True
         Tooltip         =   ""
         Top             =   225
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   135
      End
      Begin DesktopLabel Label1
         AllowAutoDeactivate=   True
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Multiline       =   False
         Scope           =   0
         Selectable      =   False
         TabIndex        =   8
         TabPanelIndex   =   1
         TabStop         =   True
         Text            =   "Database Location:"
         TextAlignment   =   3
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   156
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   134
      End
      Begin DesktopTextField DBLocation
         AllowAutoDeactivate=   True
         AllowFocusRing  =   False
         AllowSpellChecking=   False
         AllowTabs       =   False
         BackgroundColor =   &cFFFFFF
         Bold            =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Format          =   ""
         HasBorder       =   True
         Height          =   22
         Hint            =   ""
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   173
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   True
         LockTop         =   True
         MaximumCharactersAllowed=   0
         Password        =   False
         ReadOnly        =   True
         Scope           =   0
         TabIndex        =   9
         TabPanelIndex   =   1
         TabStop         =   True
         Text            =   ""
         TextAlignment   =   0
         TextColor       =   &c000000
         Tooltip         =   ""
         Top             =   154
         Transparent     =   False
         Underline       =   False
         ValidationMask  =   ""
         Visible         =   True
         Width           =   415
      End
      Begin DesktopButton ButtonRevealDBLocation
         AllowAutoDeactivate=   True
         Bold            =   False
         Cancel          =   False
         Caption         =   "Reveal"
         Default         =   False
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   600
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   False
         LockRight       =   True
         LockTop         =   True
         MacButtonStyle  =   0
         Scope           =   0
         TabIndex        =   10
         TabPanelIndex   =   1
         TabStop         =   True
         Tooltip         =   ""
         Top             =   156
         Transparent     =   False
         Underline       =   False
         Visible         =   True
         Width           =   80
      End
      Begin DesktopCheckBox CheckBoxCopyResponsesAsMarkdown
         AllowAutoDeactivate=   True
         Bold            =   False
         Caption         =   "Copy assistant responses as Markdown"
         Enabled         =   True
         FontName        =   "System"
         FontSize        =   0.0
         FontUnit        =   0
         Height          =   20
         Index           =   -2147483648
         InitialParent   =   "Panel"
         Italic          =   False
         Left            =   19
         LockBottom      =   False
         LockedInPosition=   False
         LockLeft        =   True
         LockRight       =   False
         LockTop         =   True
         Scope           =   2
         TabIndex        =   11
         TabPanelIndex   =   1
         TabStop         =   True
         Tooltip         =   "When enabled, copied AI responses preserve their original Markdown formatting instead of plain text."
         Top             =   124
         Transparent     =   False
         Underline       =   False
         Value           =   False
         Visible         =   True
         VisualState     =   0
         Width           =   300
      End
   End
End
#tag EndDesktopWindow

#tag WindowCode
	#tag Event
		Sub Opening()
		  RegisterForNotifications
		  
		  // Set toolbar icons for current appearance mode.
		  AppearanceChanged
		  
		  // Start on the General panel.
		  PushToolbarButtonWithName(BUTTON_GENERAL)
		  
		End Sub
	#tag EndEvent


	#tag MenuHandler
		Function FileClose() As Boolean Handles FileClose.Action
		  /// Closes this window when Cmd-W is pressed.
		  
		  Self.Close
		  Return True
		  
		End Function
	#tag EndMenuHandler


	#tag Method, Flags = &h21
		Private Sub AppearanceChanged()
		  /// The appearance just changed (light / dark mode switch).
		  
		  Var isDarkMode As Boolean = Color.IsDarkMode
		  
		  // Toolbar.
		  For i As Integer = 0 To MyToolbar.Count - 1
		    
		    Var button As DesktopToolbarButton = DesktopToolbarButton(MyToolbar.ButtonAt(i))
		    
		    Select Case button.Caption
		    Case BUTTON_APPEARANCE
		      button.Icon = If(IsDarkMode, settings_appearance_dark, settings_appearance_light)
		      
		    Case BUTTON_CODING
		      button.Icon = If(IsDarkMode, settings_coding_dark, settings_coding_light)
		      
		    Case BUTTON_GENERAL
		      button.Icon = If(IsDarkMode, settings_general_dark, settings_general_light)
		      
		    Case BUTTON_PROVIDERS
		      button.Icon = If(IsDarkMode, settings_providers_dark, settings_providers_light)
		      
		    Case BUTTON_TOOLS
		      button.Icon = If(IsDarkMode, settings_tools_dark, settings_tools_light)
		      
		    Else
		      // This shouldn't happen. We've forgotten a case!
		      Break
		    End Select
		    
		  Next i
		  
		  LabelModelCapabilities.TextColor = Color.LightGray
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4170706C696573207468652063757272656E74207468656D6520636F6C6F75727320616E64206E6F74696669650732074686520737973746056D2E
		Private Sub ApplyThemeChanges()
		  /// Applies the current theme colours and notifies the system.
		  ///
		  /// This is called after any colour change to update the chat UI live.
		  
		  If mWorkingTheme = Nil Then Return
		  
		  // Determine if the original theme is built-in by checking the popup menu.
		  // We can't use mWorkingTheme.IsBuiltIn because clones always have IsBuiltIn = False.
		  Var isBuiltIn As Boolean = False
		  Var selectedIndex As Integer = PopupMenuTheme.SelectedRowIndex
		  If selectedIndex >= 0 Then
		    Var tagVariant As Variant = PopupMenuTheme.RowTagAt(selectedIndex)
		    If tagVariant IsA Theme Then
		      Var originalTheme As Theme = tagVariant
		      isBuiltIn = originalTheme.IsBuiltIn
		    End If
		  End If
		  
		  // Save the changes appropriately based on theme type.
		  If isBuiltIn Then
		    // Save as a preset theme override.
		    App.Preferences.SetPresetThemeOverride(mWorkingTheme)
		    
		    // Update the popup menu's row tag so switching themes and back works correctly.
		    // Create a clone with IsBuiltIn = True to match the original preset theme's type.
		    Var updatedTheme As Theme = mWorkingTheme.Clone
		    updatedTheme.IsBuiltIn = True
		    PopupMenuTheme.RowTagAt(selectedIndex) = updatedTheme
		    
		    // Add asterisk to the popup row text if not already present.
		    Var currentRowText As String = PopupMenuTheme.RowTextAt(selectedIndex)
		    If Not currentRowText.EndsWith("*") Then
		      // RowTextAt is read-only, so we must remove and re-add the row.
		      PopupMenuTheme.RemoveRowAt(selectedIndex)
		      PopupMenuTheme.AddRowAt(selectedIndex, currentRowText + "*")
		      PopupMenuTheme.RowTagAt(selectedIndex) = updatedTheme
		      PopupMenuTheme.SelectedRowIndex = selectedIndex
		    End If
		  Else
		    // Save as a custom theme.
		    ThemeManager.SaveCustomTheme(mWorkingTheme)
		  End If
		  
		  // Set as the active theme.
		  ThemeManager.SetActiveTheme(mWorkingTheme)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 43726561746573206120636C69656E7420666F7220746865207370656369666965642070726F76696465722E2052657475726E73204E696C206966207468652070726F76696465722063616E6E6F742062652063726561746564206F7220697320756E6B6E6F776E2E
		Private Function CreateClientForProvider(provider As ModelProviderDetails) As LLMClient
		  /// Creates a client for the specified provider.
		  /// Returns Nil if the provider cannot be created or is unknown.
		  
		  If provider = Nil Then Return Nil
		  
		  Select Case provider.Name
		  Case ProvidersListBox.BUILTIN_ANTHROPIC
		    Return New ClaudeClient(provider.APIKey)
		    
		  Case ProvidersListBox.BUILTIN_OPENAI
		    Return New OpenAIClient(provider.APIKey)
		    
		  Case ProvidersListBox.BUILTIN_GEMINI
		    Return New GeminiClient(provider.APIKey)
		    
		  Case ProvidersListBox.BUILTIN_OLLAMA
		    If provider.Endpoint <> "" Then
		      Return New OllamaClient(provider.Endpoint)
		    Else
		      Return New OllamaClient
		    End If
		    
		  Case ProvidersListBox.BUILTIN_LMSTUDIO
		    If provider.Endpoint <> "" Then
		      Return New LMStudioClient(provider.Endpoint)
		    Else
		      Return New LMStudioClient
		    End If
		    
		  Else
		    // For custom OpenAI-compatible providers.
		    If provider.Endpoint <> "" And provider.APIKey <> "" Then
		      Return New OpenAIClient(provider.APIKey, provider.Endpoint)
		    End If
		  End Select
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6573206120666F6E7420636861E6765206E6F746966696361746796F6E2066726F6D2074686520466F6E74734C697374626F782E
		Private Sub HandleFontChanged(data As Variant)
		  /// Handles a font change notification from the FontsListbox.
		  
		  If mWorkingTheme = Nil Then Return
		  If data = Nil Then Return
		  
		  Var info As Dictionary = data
		  Var propertyKey As String = info.Value("propertyKey")
		  Var newFontFamily As String = info.Value("fontFamily")
		  Var newFontSize As Integer = info.Value("fontSize")
		  
		  // Update the working theme with the new font.
		  Select Case propertyKey
		  Case "FontUI"
		    mWorkingTheme.FontUIFamily = newFontFamily
		    mWorkingTheme.FontUISize = newFontSize
		  Case "FontSmallUI"
		    mWorkingTheme.FontSmallUIFamily = newFontFamily
		    mWorkingTheme.FontSmallUISize = newFontSize
		  Case "FontConversation"
		    mWorkingTheme.FontConversationFamily = newFontFamily
		    mWorkingTheme.FontConversationSize = newFontSize
		  Case "FontCode"
		    mWorkingTheme.FontCodeFamily = newFontFamily
		    mWorkingTheme.FontCodeSize = newFontSize
		  End Select
		  
		  // Apply and save the changes.
		  ApplyThemeChanges
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E732054727565206966207468652070726F766964657220697320612062756C696C742D696E206F6E65207468617420646F6573206E6F74207265717569726520616E204150492D6B65792E
		Private Function IsAPIKeyDisabledForProvider(provider As ModelProviderDetails) As Boolean
		  /// Returns True if the provider is a built-in one that does not require an API key.
		  
		  If provider = Nil Then Return True
		  
		  Select Case provider.Name
		  Case ProvidersListBox.BUILTIN_OLLAMA, ProvidersListBox.BUILTIN_LMSTUDIO
		    Return True
		  Else
		    Return False
		  End Select
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320547275652069662074686520656E64706F696E74206669656C642073686F756C6420626520656D70747920616E642064697361626C656420666F722074686520676976656E2070726F76696465722E
		Private Function IsEndpointDisabledForProvider(provider As ModelProviderDetails) As Boolean
		  /// Returns True if the endpoint field should be empty and disabled for the given provider.
		  
		  If provider = Nil Then Return True
		  
		  Select Case provider.Name
		  Case ProvidersListBox.BUILTIN_ANTHROPIC, ProvidersListBox.BUILTIN_OPENAI, ProvidersListBox.BUILTIN_GEMINI
		    Return True
		  Else
		    Return False
		  End Select
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320547275652069662074686520676976656E2070726F76696465722073757070FF727473206120636F6E6669677572600626C65206D617820636F6E74657874206C656E6774682
		Private Function IsMaxContextLengthEnabledForProvider(provider As ModelProviderDetails) As Boolean
		  /// Returns True if the given provider supports a configurable max context length.
		  
		  If provider = Nil Then Return False
		  
		  Select Case provider.Name
		  Case ProvidersListBox.BUILTIN_OLLAMA, ProvidersListBox.BUILTIN_LMSTUDIO
		    Return True
		  Else
		    Return False
		  End Select
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320547275652069662074686520676976656E2070726F76696465722063616E6E6F742062652072656D6F7665642028692E652E2069742773206275696C742D696E292E
		Private Function IsProviderRemovable(provider As ModelProviderDetails) As Boolean
		  /// Returns True if the given provider can be removed (i.e. it's not built-in).
		  
		  If provider = Nil Then Return False
		  
		  // Built-in providers cannot be removed.
		  Return Not provider.IsBuiltIn
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub NotificationReceived(n As Notification)
		  // Part of the NotificationListener interface.
		  
		  Select Case n.Key
		  Case Notifications.APPEARANCE_CHANGED
		    AppearanceChanged
		    
		  Case "FontListbox.FontChanged"
		    // A font was changed in the fonts listbox.
		    HandleFontChanged(n.Data)
		  End Select
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 507573682074686520746F6F6C62617220627574746F6E20776974682074686520737065636966696564206E616D652E
		Private Sub PushToolbarButtonWithName(buttonName As String)
		  /// Push the toolbar button with the specified name.
		  
		  Select Case buttonName
		  Case BUTTON_GENERAL
		    UpdateGeneralPanelControls
		    Panel.SelectedPanelIndex = PANEL_GENERAL
		    
		  Case BUTTON_PROVIDERS
		    UpdateProvidersPanelControls
		    Panel.SelectedPanelIndex = PANEL_PROVIDERS
		    
		  Case BUTTON_TOOLS
		    UpdateToolsPanelControls
		    Panel.SelectedPanelIndex = PANEL_TOOLS
		    MyTools.SetFocus
		    
		  Case BUTTON_CODING
		    UpdateCodingPanelControls
		    Panel.SelectedPanelIndex = PANEL_CODING
		    
		  Case BUTTON_APPEARANCE
		    UpdateAppearancePanelControls
		    Panel.SelectedPanelIndex = PANEL_APPEARANCE
		    
		  Else
		    LogKit.Error("Unable to push Preferences window button named `" + buttonName + "` as unknown.")
		    Return
		  End Select
		  
		  // Ensure the button to press is toggled on and the others are toggled off.
		  For i As Integer = 0 To MyToolbar.Count - 1
		    If MyToolbar.ButtonAt(i) IsA DesktopToolbarButton Then
		      Var button As DesktopToolbarButton = DesktopToolbarButton(MyToolbar.ButtonAt(i))
		      button.Pressed = button.Caption = buttonName
		    End If
		  Next i
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5175657269657320616E204D4350207365727665722028444254746F6F6C2920666F7220697473206578706F73656420746F6F6C732E2052657475726E7320616E206172726179206F6620746F6F6C206E616D6573206F7220616E20656D70747920617272617920696620746865207365727665722063616E6E6F74206265207175657269656420286F722068617320746F6F6C73292E
		Private Function QueryMCPServerTools(tool As DBTool) As String()
		  /// Queries an MCP server (DBTool) for its exposed tools.
		  /// Returns an array of tool names or an empty array if the server
		  /// cannot be queried (or has no tools).
		  
		  Var toolNames() As String
		  
		  If tool = Nil Then Return toolNames
		  If Not tool.IsMCPServer Then Return toolNames
		  
		  // First, check if the MCPRegistry already has the tool names cached.
		  Var cachedNames() As String = MCPRegistry.GetToolNamesForServer(tool.Name)
		  If cachedNames.Count > 0 Then
		    Return cachedNames
		  End If
		  
		  // Not cached - need to query the MCP server directly.
		  Try
		    Var client As New MCPClient(tool.Command, tool.Arguments)
		    
		    If client.Start Then
		      Var llmTools() As LLMTool = client.ListTools
		      
		      For Each llmTool As LLMTool In llmTools
		        toolNames.Add(llmTool.Name)
		      Next llmTool
		      
		      // Sort alphabetically.
		      toolNames.Sort
		      
		      // Shutdown the client.
		      client.Shutdown
		    End If
		  Catch e As RuntimeException
		    // Failed to query the server - return empty array.
		    LogKit.Warning("Failed to query MCP server '" + tool.Name + "': " + e.Message)
		  End Try
		  
		  Return toolNames
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 51756572696573206120737065636966696320746F6F6C27732064656363726970696F6E2066726F6D20616E204D4350207365727665722E2052657475726E7320616E20656D70747920737472696E67206966206E6F7420666F756E64206F72206F6E206572726F722E
		Private Function QueryMCPToolDescription(tool As DBTool, toolName As String) As String
		  /// Queries a specific tool's description from an MCP server.
		  /// Returns an empty string if not found or on error.
		  
		  If tool = Nil Or toolName = "" Then Return ""
		  If Not tool.IsMCPServer Then Return ""
		  
		  Try
		    Var client As New MCPClient(tool.Command, tool.Arguments)
		    
		    If client.Start Then
		      Var llmTools() As LLMTool = client.ListTools
		      
		      For Each llmTool As LLMTool In llmTools
		        If llmTool.Name = toolName Then
		          client.Shutdown
		          Return llmTool.Description
		        End If
		      Next llmTool
		      
		      client.Shutdown
		    End If
		  Catch e As RuntimeException
		    LogKit.Warning("Failed to query MCP tool description for '" + toolName + "': " + e.Message)
		  End Try
		  
		  Return ""
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656672657368657320746865020636F6C6F757220646973706C617920636F6E74726F6C7320776974682074686520637057272656E74207468656D6520636F6C6F7572732E
		Private Sub RefreshColourDisplays()
		  /// Refreshes the colour display controls with the current theme colours.
		  
		  If mWorkingTheme = Nil Then Return
		  
		  // Populate the theme colours listbox (backgrounds, text, accents, borders).
		  ColourListboxTheme.UpdateColoursFromTheme(mWorkingTheme, True)
		  
		  // Populate the syntax highlighting colours listbox.
		  ColourListboxSyntax.UpdateColoursFromTheme(mWorkingTheme, False)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656672657368657320746865020666F6E7420646973706C617920636F6E74726F6C7320776974682074686520637572726956E74207468656D6520666F6E74732E
		Private Sub RefreshFontDisplays()
		  /// Refreshes the font display controls with the current theme fonts.
		  
		  If mWorkingTheme = Nil Then Return
		  
		  // Populate the fonts listbox.
		  FontsListbox.UpdateFontsFromTheme(mWorkingTheme)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656672657368657320746865206D6F64656C7320706F70757020666F7220746865207370656369666965642070726F76696465722E205468697320697320616E20617379636E6368726F6E6F7573206F7065726174696F6E2E
		Private Sub RefreshModelsForProvider(provider As ModelProviderDetails)
		  /// Refreshes the models popup for the specified provider. This is a blocking call.
		  
		  If provider = Nil Then Return
		  
		  PopupModels.RemoveAllRows
		  
		  Var client As LLMClient = CreateClientForProvider(provider)
		  If client = Nil Then Return
		  
		  Try
		    Var modelNames() As String = client.GetChatModelNames(10)
		    For Each modelName As String In modelNames
		      PopupModels.AddRow(modelName)
		    Next modelName
		    
		    // Select the current default model if it exists.
		    If provider.DefaultModel <> "" Then
		      For i As Integer = 0 To PopupModels.LastRowIndex
		        If PopupModels.RowTextAt(i) = provider.DefaultModel Then
		          PopupModels.SelectedRowIndex = i
		          Exit
		        End If
		      Next i
		    End If
		  Catch e As RuntimeException
		    LogKit.Error("Failed to refresh models for provider " + provider.Name + ": " + e.Message)
		    
		    // Display an error message to the user.
		    Var errorMessage As String = "Failed to refresh models for " + provider.Name + "."
		    If e.Message <> "" Then
		      errorMessage = errorMessage + EndOfLine + EndOfLine + "Error: " + e.Message
		    End If
		    errorMessage = errorMessage + EndOfLine + EndOfLine + _
		    "Please check your API key and endpoint settings."
		    
		    MessageBox(errorMessage)
		  End Try
		  
		  // Update the model capabilities warning label.
		  UpdateModelCapabilitiesLabel
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656769737465727320746869732077696E646F7720666F72206E6F74696669636174696F6E7320776527726520696E746572657374656420696E2E
		Private Sub RegisterForNotifications()
		  /// Registers this window for notifications we're interested in.
		  
		  Self.ListenForKey(Notifications.APPEARANCE_CHANGED)
		  Self.ListenForKey("FontListbox.FontChanged")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53617665732074686520637572726E65742070726F76696465722073657474696E677320746F207468652070726566657265636E65732E
		Private Sub SaveCurrentProviderSettings()
		  /// Saves the current provider settings to the preferences.
		  
		  If UpdatingControls Then Return
		  
		  Var selectedProvider As ModelProviderDetails = MyProviders.SelectedProvider
		  If selectedProvider = Nil Then Return
		  
		  // Get the current values from the UI.
		  Var newAPIKey As String = APIKey.Text
		  Var newEndpoint As String = Endpoint.Text
		  Var newDefaultModel As String = ""
		  If PopupModels.SelectedRowIndex >= 0 Then
		    newDefaultModel = PopupModels.RowTextAt(PopupModels.SelectedRowIndex)
		  End If
		  Var newIsDefault As Boolean = CheckBoxDefaultProvider.Value
		  
		  // Parse max context length (0 means use model default).
		  Var newMaxContextLength As Integer = 0
		  If MaxContextLengthField.Text.Trim <> "" Then
		    newMaxContextLength = Integer.FromString(MaxContextLengthField.Text.Trim, Locale.Raw)
		    // Clamp to minimum of 2048 if a non-zero value was entered.
		    If newMaxContextLength > 0 And newMaxContextLength < 2048 Then
		      newMaxContextLength = 2048
		    End If
		    // Discard negative values.
		    If newMaxContextLength < 0 Then
		      newMaxContextLength = 0
		    End If
		  End If
		  
		  // Get all providers and update the matching one.
		  Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		  
		  For i As Integer = 0 To providers.LastIndex
		    Var p As ModelProviderDetails = providers(i)
		    
		    If p.Name = selectedProvider.Name Then
		      // This is the selected provider - update its values.
		      If Not IsAPIKeyDisabledForProvider(p) Then
		        p.APIKey = newAPIKey
		      End If
		      If Not IsEndpointDisabledForProvider(p) Then
		        p.Endpoint = newEndpoint
		      End If
		      p.DefaultModel = newDefaultModel
		      p.IsDefault = newIsDefault
		      If IsMaxContextLengthEnabledForProvider(p) Then
		        p.MaxContextLength = newMaxContextLength
		      End If
		      
		      // Also update the RowTag so the listbox stays in sync.
		      selectedProvider.APIKey = p.APIKey
		      selectedProvider.Endpoint = p.Endpoint
		      selectedProvider.DefaultModel = p.DefaultModel
		      selectedProvider.IsDefault = p.IsDefault
		      selectedProvider.MaxContextLength = p.MaxContextLength
		    Else
		      // If we're setting a new default, unset all others.
		      If newIsDefault Then
		        p.IsDefault = False
		      End If
		    End If
		  Next i
		  
		  App.Preferences.SetProviders(providers)
		  
		  // Notify if the default provider's settings changed (model or default status).
		  If newIsDefault Or selectedProvider.IsDefault Then
		    NotificationCentre.Send(Self, Notifications.MODEL_CHANGED)
		  End If
		  
		  // Refresh the listbox to update the checkmark if default changed.
		  If newIsDefault Then
		    // Update all RowTags to reflect the new default status.
		    For i As Integer = 0 To MyProviders.LastRowIndex
		      Var tagVariant As Variant = MyProviders.RowTagAt(i)
		      If tagVariant IsA ModelProviderDetails Then
		        Var tagProvider As ModelProviderDetails = tagVariant
		        tagProvider.IsDefault = (tagProvider.Name = selectedProvider.Name)
		      End If
		    Next i
		    MyProviders.Refresh
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5570646174657320616C6C20636F6E74726F6C73206F6E2074686520417070656172616E63652070616E656C20746F2074686569722063757272656E746C792073617665642076616C7565732E
		Private Sub UpdateAppearancePanelControls()
		  /// Updates all controls on the Appearance panel to their currently saved values.
		  
		  UpdatingControls = True
		  
		  // Load the automatic appearance switching preference.
		  CheckBoxAutomaticallySwitchAppearance.Value = App.Preferences.AutoSwitchAppearance
		  
		  // Populate the theme popup with all available themes.
		  PopupMenuTheme.RemoveAllRows
		  Var themes() As Theme = ThemeManager.GetAllThemes
		  Var activeThemeName As String = App.Preferences.ActiveThemeName
		  Var selectedIndex As Integer = 0
		  
		  For i As Integer = 0 To themes.LastIndex
		    Var t As Theme = themes(i)
		    Var displayName As String = t.Name
		    
		    // Add asterisk for built-in themes that have been customized.
		    If t.IsBuiltIn And App.Preferences.HasPresetThemeOverride(t.Name) Then
		      displayName = displayName + "*"
		    End If
		    
		    PopupMenuTheme.AddRow(displayName)
		    PopupMenuTheme.RowTagAt(i) = t
		    
		    // Track which row to select.
		    If t.Name = activeThemeName Then
		      selectedIndex = i
		    End If
		  Next i
		  
		  PopupMenuTheme.SelectedRowIndex = selectedIndex
		  
		  // Load the selected theme for editing.
		  If selectedIndex >= 0 And selectedIndex <= themes.LastIndex Then
		    mWorkingTheme = themes(selectedIndex).Clone
		  Else
		    mWorkingTheme = ThemeManager.CreateDarkTheme.Clone
		  End If
		  
		  // Update button states based on whether this is a built-in theme.
		  UpdateThemeButtonStates
		  
		  // Refresh colour displays (when Canvas controls are added).
		  RefreshColourDisplays
		  
		  // Refresh font displays.
		  RefreshFontDisplays
		  
		  UpdatingControls = False
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5570646174657320616C6C20636F6E74726F6C73206F6E2074686520436F64696E672070616E656C20746F2074686569722063757272656E746C792073617665642076616C7565732E
		Private Sub UpdateCodingPanelControls()
		  /// Updates all controls on the Coding panel to their currently saved values.
		  
		  UpdatingControls = True
		  
		  // Load the base system prompt.
		  TextAreaSystemPrompt.Text = App.Preferences.BaseSystemPrompt
		  
		  // Populate the API Version popup.
		  PopupApiVersion.RemoveAllRows
		  PopupApiVersion.AddRow(CodeStyleOptions.ApiVersionLabel(CodeStyleOptions.ApiVersionApi2Only))
		  PopupApiVersion.AddRow(CodeStyleOptions.ApiVersionLabel(CodeStyleOptions.ApiVersionAllowDeprecated))
		  PopupApiVersion.SelectedRowIndex = App.Preferences.ApiVersion
		  
		  // Populate the Comment Style popup.
		  PopupCommentStyle.RemoveAllRows
		  PopupCommentStyle.AddRow(CodeStyleOptions.CommentStyleLabel(CodeStyleOptions.CommentDoubleSlash))
		  PopupCommentStyle.AddRow(CodeStyleOptions.CommentStyleLabel(CodeStyleOptions.CommentApostrophe))
		  PopupCommentStyle.AddRow(CodeStyleOptions.CommentStyleLabel(CodeStyleOptions.CommentMinimal))
		  PopupCommentStyle.SelectedRowIndex = App.Preferences.CommentStyle
		  
		  // Populate the Method Docs popup.
		  PopupMethodDocs.RemoveAllRows
		  PopupMethodDocs.AddRow(CodeStyleOptions.MethodDocsLabel(CodeStyleOptions.MethodDocsAlways))
		  PopupMethodDocs.AddRow(CodeStyleOptions.MethodDocsLabel(CodeStyleOptions.MethodDocsWhenComplex))
		  PopupMethodDocs.AddRow(CodeStyleOptions.MethodDocsLabel(CodeStyleOptions.MethodDocsNever))
		  PopupMethodDocs.SelectedRowIndex = App.Preferences.MethodDocs
		  
		  // Load the custom instructions.
		  TextAreaCustomInstructions.Text = App.Preferences.CustomInstructions
		  
		  UpdatingControls = False
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5570646174657320746865204564697420746F6F6C20627574746F6E2073746174652062617365206F6E207468652073656C656374656420746F6F6C2E
		Private Sub UpdateEditToolButtonState()
		  /// Updates the Edit tool button state based on the selected tool.
		  /// The button is disabled if no tool is selected or if a built-in tool is selected.
		  
		  Var tool As DBTool = MyTools.SelectedTool
		  
		  If tool = Nil Then
		    // No tool selected - disable the edit button.
		    ButtonEditTool.Enabled = False
		  ElseIf tool.BuiltIn Then
		    // Built-in tool selected - disable the edit button.
		    ButtonEditTool.Enabled = False
		  Else
		    // User tool selected - enable the edit button.
		    ButtonEditTool.Enabled = True
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5570646174657320616C6C20636F6E74726F6C73206F6E207468652047656E6572616C2070616E656C20746F2074686569722063757272656E746C792073617665642076616C7565732E
		Private Sub UpdateGeneralPanelControls()
		  /// Updates all controls on the General panel to their currently saved values.
		  
		  UpdatingControls = True
		  
		  // Load the expand thinking preference.
		  CheckBoxExpandThinking.Value = App.Preferences.ExpandThinkingByDefault
		  
		  // Load the expand tool calls preference.
		  CheckBoxExpandToolCalls.Value = App.Preferences.ExpandToolCallsByDefault
		  
		  // Load the auto-compact preference.
		  CheckBoxAutoCompact.Value = App.Preferences.AutoCompactEnabled
		  
		  // Load the compaction threshold preference (convert from 0.0-1.0 to 1-99).
		  Var thresholdPercent As Integer = Floor(App.Preferences.CompactionWarningThreshold * 100)
		  TextFieldCompactThreshold.Text = thresholdPercent.ToString
		  
		  // Load the copy responses as markdown preference.
		  CheckBoxCopyResponsesAsMarkdown.Value = App.Preferences.CopyResponsesAsMarkdown
		  
		  // Display the database file path.
		  If DatabaseManager.DatabaseFile <> Nil Then
		    DBLocation.Text = DatabaseManager.DatabaseFile.NativePath
		  Else
		    DBLocation.Text = ""
		  End If
		  
		  UpdatingControls = False
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5570646174657320746865204C6162656C4D6F64656C4361706162696C6974696573206C6162656C206261736564206F6E207468652073656C65637465642070726F766964657220616E64206D6F64656C2E
		Private Sub UpdateModelCapabilitiesLabel()
		  /// Updates the LabelModelCapabilities label based on the selected provider and model.
		  ///
		  /// - Anthropic, OpenAI, Gemini: Assume tools are supported (label is empty).
		  /// - Ollama: Check if the model supports tools via its capabilities.
		  /// - LM Studio: Check if the model supports tool_use via its capabilities.
		  /// - Other (custom OpenAI-compatible): Show generic unknown warning.
		  
		  Var provider As ModelProviderDetails = MyProviders.SelectedProvider
		  
		  // No provider selected - clear the label.
		  If provider = Nil Then
		    LabelModelCapabilities.Text = ""
		    Return
		  End If
		  
		  // Get the selected model name.
		  Var modelName As String = ""
		  If PopupModels.SelectedRowIndex >= 0 Then
		    modelName = PopupModels.RowTextAt(PopupModels.SelectedRowIndex)
		  End If
		  
		  Select Case provider.Name
		  Case ProvidersListBox.BUILTIN_ANTHROPIC, ProvidersListBox.BUILTIN_OPENAI, ProvidersListBox.BUILTIN_GEMINI
		    // Cloud providers - assume tools are supported.
		    LabelModelCapabilities.Text = ""
		    
		  Case ProvidersListBox.BUILTIN_OLLAMA
		    // Ollama - check model capabilities if we have a model selected.
		    If modelName = "" Then
		      LabelModelCapabilities.Text = ""
		      Return
		    End If
		    
		    Try
		      // Create a client to query the model details.
		      Var client As OllamaClient
		      If provider.Endpoint <> "" Then
		        client = New OllamaClient(provider.Endpoint)
		      Else
		        client = New OllamaClient
		      End If
		      
		      // Get model details (blocking call).
		      Var model As LLMModel = client.GetModelDetails(modelName, 5)
		      If model = Nil Or Not (model IsA OllamaModel) Then
		        // Couldn't get model details - assume unknown.
		        LabelModelCapabilities.Text = ""
		        Return
		      End If
		      
		      Var ollamaModel As OllamaModel = OllamaModel(model)
		      If ollamaModel.Capabilities.HasKey("tools") Then
		        LabelModelCapabilities.Text = ""
		      Else
		        LabelModelCapabilities.Text = "This model does not support tool calling."
		      End If
		      
		    Catch e As RuntimeException
		      // Network error or other issue - clear the label silently.
		      LabelModelCapabilities.Text = ""
		    End Try
		    
		  Case ProvidersListBox.BUILTIN_LMSTUDIO
		    // LM Studio - check model capabilities if we have a model selected.
		    If modelName = "" Then
		      LabelModelCapabilities.Text = ""
		      Return
		    End If
		    
		    Try
		      // Create a client to query the model details.
		      Var client As LMStudioClient
		      If provider.Endpoint <> "" Then
		        client = New LMStudioClient(provider.Endpoint)
		      Else
		        client = New LMStudioClient
		      End If
		      
		      // Get model details (blocking call).
		      Var model As LLMModel = client.GetModelDetails(modelName, 5)
		      If model = Nil Or Not (model IsA LMStudioModel) Then
		        // Couldn't get model details - assume unknown.
		        LabelModelCapabilities.Text = ""
		        Return
		      End If
		      
		      Var lmStudioModel As LMStudioModel = LMStudioModel(model)
		      If lmStudioModel.SupportsTools Then
		        LabelModelCapabilities.Text = ""
		      Else
		        LabelModelCapabilities.Text = "This model does not support tool calling."
		      End If
		      
		    Catch e As RuntimeException
		      // Network error or other issue - clear the label silently.
		      LabelModelCapabilities.Text = ""
		    End Try
		    
		  Else
		    // Custom OpenAI-compatible provider - unknown capability.
		    LabelModelCapabilities.Text = "It is unknown if this model supports tool calling. Functionality may be unpredictable."
		    
		  End Select
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5570646174657320616C6C20636F6E74726F6C73206F6E207468652050726F7669646572732070616E656C20746F2074686569722063757272656E746C792073617665642076616C7565732E
		Private Sub UpdateProvidersPanelControls()
		  /// Updates all controls on the Providers panel to their currently saved values.
		  
		  UpdatingControls = True
		  
		  // Clear and repopulate the providers listbox.
		  MyProviders.RemoveAllRows
		  
		  Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		  
		  For Each provider As ModelProviderDetails In providers
		    MyProviders.AddRow(provider.Name)
		    MyProviders.RowTagAt(MyProviders.LastRowIndex) = provider
		  Next provider
		  
		  // Sort the listbox alphabetically by provider name.
		  MyProviders.SortingColumn = 0
		  MyProviders.Sort
		  
		  // Select the default provider, or the first row if no default is set.
		  If MyProviders.RowCount > 0 Then
		    Var defaultIndex As Integer = MyProviders.DefaultProviderIndex
		    If defaultIndex >= 0 Then
		      MyProviders.SelectedRowIndex = defaultIndex
		    Else
		      MyProviders.SelectedRowIndex = 0
		    End If
		  End If
		  
		  UpdatingControls = False
		  
		  // Update the controls for the selected provider.
		  UpdateSelectedProviderControls
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 55706461746573207468652063757272656E742070726F76696465722073656C656374696F6E20616E6420726566726573686573207468652066696C656420636F6E74726F6C732E
		Private Sub UpdateSelectedProviderControls()
		  /// Updates the field controls based on the currently selected provider.
		  
		  UpdatingControls = True
		  
		  Var provider As ModelProviderDetails = MyProviders.SelectedProvider
		  
		  If provider = Nil Then
		    // No provider selected - disable all fields.
		    APIKey.Text = ""
		    APIKey.Enabled = False
		    APIKey.Hint = ""
		    Endpoint.Text = ""
		    Endpoint.Enabled = False
		    Endpoint.Hint = ""
		    PopupModels.RemoveAllRows
		    PopupModels.Enabled = False
		    ButtonRefreshModels.Enabled = False
		    CheckBoxDefaultProvider.Value = False
		    CheckBoxDefaultProvider.Enabled = False
		    MaxContextLengthField.Text = ""
		    MaxContextLengthField.Enabled = False
		    MaxContextLengthField.Hint = ""
		    Button2.Enabled = False
		  Else
		    // Provider selected - update fields.
		    
		    // API Key field.
		    If IsAPIKeyDisabledForProvider(provider) Then
		      APIKey.Text = ""
		      APIKey.Enabled = False
		      APIKey.Hint = "Not needed"
		    Else
		      APIKey.Text = provider.APIKey
		      APIKey.Enabled = True
		      // Set hint based on provider type.
		      If provider.IsBuiltIn Then
		        // Built-in cloud providers (Anthropic, OpenAI, Gemini) require an API key.
		        APIKey.Hint = "Required"
		      Else
		        // Custom OpenAI-compatible providers may or may not need an API key.
		        APIKey.Hint = "May be required"
		      End If
		    End If
		    
		    // Endpoint field.
		    If IsEndpointDisabledForProvider(provider) Then
		      Endpoint.Text = ""
		      Endpoint.Enabled = False
		      Endpoint.Hint = "Not needed"
		    Else
		      Endpoint.Text = provider.Endpoint
		      Endpoint.Enabled = True
		      // Ollama, LM Studio, and custom providers all need an endpoint.
		      Endpoint.Hint = "Required"
		    End If
		    
		    // Max context length field.
		    If IsMaxContextLengthEnabledForProvider(provider) Then
		      MaxContextLengthField.Enabled = True
		      MaxContextLengthField.Hint = "Model maximum"
		      If provider.MaxContextLength > 0 Then
		        MaxContextLengthField.Text = Str(provider.MaxContextLength)
		      Else
		        MaxContextLengthField.Text = ""
		      End If
		    Else
		      MaxContextLengthField.Text = ""
		      MaxContextLengthField.Enabled = False
		      MaxContextLengthField.Hint = "Not editable"
		    End If
		    
		    // Default provider checkbox.
		    CheckBoxDefaultProvider.Value = provider.IsDefault
		    CheckBoxDefaultProvider.Enabled = True
		    
		    // Enable models controls.
		    PopupModels.Enabled = True
		    ButtonRefreshModels.Enabled = True
		    
		    // Populate models popup if we have a default model set.
		    PopupModels.RemoveAllRows
		    If provider.DefaultModel <> "" Then
		      PopupModels.AddRow(provider.DefaultModel)
		      PopupModels.SelectedRowIndex = 0
		    End If
		    
		    // Remove button - only enabled for non-built-in providers.
		    Button2.Enabled = IsProviderRemovable(provider)
		  End If
		  
		  UpdatingControls = False
		  
		  // Update the model capabilities warning label.
		  UpdateModelCapabilitiesLabel
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 55706461746573207468652074686506D6520627574746F6E207374617465732062617360564206F6E207768657468657220746865206163746976652074686506D65206973206275696C742D696E2
		Private Sub UpdateThemeButtonStates()
		  /// Updates the theme button states based on whether the active theme is built-in.
		  /// Built-in themes cannot be deleted but can have defaults restored.
		  /// Custom themes can be deleted but have no defaults to restore.
		  
		  If mWorkingTheme = Nil Then
		    ButtonDeleteTheme.Enabled = False
		    ButtonRestoreDefaults.Enabled = False
		    Return
		  End If
		  
		  // Get the original theme from the popup menu to check IsBuiltIn.
		  // We need to check the original because mWorkingTheme is a clone and clones have IsBuiltIn = False.
		  Var isBuiltIn As Boolean = False
		  Var selectedIndex As Integer = PopupMenuTheme.SelectedRowIndex
		  If selectedIndex >= 0 Then
		    Var tagVariant As Variant = PopupMenuTheme.RowTagAt(selectedIndex)
		    If tagVariant IsA Theme Then
		      Var originalTheme As Theme = tagVariant
		      isBuiltIn = originalTheme.IsBuiltIn
		    End If
		  End If
		  
		  // Built-in themes cannot be deleted but can be restored to defaults.
		  ButtonDeleteTheme.Enabled = Not isBuiltIn
		  ButtonRestoreDefaults.Enabled = isBuiltIn
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5570646174657320616C6C20636F6E74726F6C73206F6E2074686520546F6F6C732070616E656C20746F2074686569722063757272656E746C792073617665642076616C7565732E
		Private Sub UpdateToolsPanelControls()
		  /// Updates all controls on the Tools panel to their currently saved values.
		  /// For MCP servers, queries the server for its exposed tools and stores them
		  /// in the DBTool.ToolNames property. Children are populated when expanded.
		  
		  // Show wait cursor as querying MCP servers can be slow.
		  Self.MouseCursor = System.Cursors.Wait
		  
		  // Clear and repopulate the tools listbox.
		  MyTools.RemoveAllRows
		  
		  // Fetch all tools from the database.
		  Var tools() As DBTool = DatabaseManager.Tools
		  
		  For Each tool As DBTool In tools
		    // Check if this is an MCP server that should have child rows.
		    If tool.IsMCPServer Then
		      // Query the MCP server for its exposed tools and store in tool.ToolNames.
		      tool.ToolNames = QueryMCPServerTools(tool)
		      
		      If tool.ToolNames.Count > 0 Then
		        // Add as expandable row - children will be added in ExpandRow event.
		        MyTools.AddExpandableRow(tool.Name)
		        MyTools.RowTagAt(MyTools.LastRowIndex) = tool
		      Else
		        // No tools discovered - add as regular row.
		        MyTools.AddRow(tool.Name)
		        MyTools.RowTagAt(MyTools.LastRowIndex) = tool
		      End If
		    Else
		      // Not an MCP server - add as regular row.
		      MyTools.AddRow(tool.Name)
		      MyTools.RowTagAt(MyTools.LastRowIndex) = tool
		    End If
		  Next tool
		  
		  // Select the first row if there are any tools.
		  If MyTools.RowCount > 0 Then
		    MyTools.SelectedRowIndex = 0
		  End If
		  
		  // Update the edit button state based on the selected tool.
		  UpdateEditToolButtonState
		  
		  // Reset cursor.
		  Self.MouseCursor = Nil
		  
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21, Description = 546865207468656D65206265696E672065646974656402062E
		Private mWorkingTheme As Theme
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 49662054727565207468656E207765206172652070726F6772616D6D61746963616C6C79207570646174696E6720636F6E74726F6C73206F6E20746869732077696E646F772E205468697320666C6167206C657473207573206B6E6F772077686574686572207765206E65656420746F2073617665206368616E67657320746F2074686520707265666572656E6365732066696C65206F72206E6F742E
		Private UpdatingControls As Boolean = False
	#tag EndProperty


	#tag Constant, Name = BUTTON_APPEARANCE, Type = String, Dynamic = False, Default = \"Appearance", Scope = Private
	#tag EndConstant

	#tag Constant, Name = BUTTON_CODING, Type = String, Dynamic = False, Default = \"Coding", Scope = Private
	#tag EndConstant

	#tag Constant, Name = BUTTON_GENERAL, Type = String, Dynamic = False, Default = \"General", Scope = Private
	#tag EndConstant

	#tag Constant, Name = BUTTON_PROVIDERS, Type = String, Dynamic = False, Default = \"Providers", Scope = Private
	#tag EndConstant

	#tag Constant, Name = BUTTON_TOOLS, Type = String, Dynamic = False, Default = \"Tools", Scope = Private
	#tag EndConstant

	#tag Constant, Name = MIN_COMPACT_THRESHOLD_PERCENT, Type = Double, Dynamic = False, Default = \"25", Scope = Private, Description = 4D696E696D756D20636F6D706163746F6E207468726573686F6C642070657263656E746167652E
	#tag EndConstant

	#tag Constant, Name = PANEL_APPEARANCE, Type = Double, Dynamic = False, Default = \"4", Scope = Private
	#tag EndConstant

	#tag Constant, Name = PANEL_CODING, Type = Double, Dynamic = False, Default = \"3", Scope = Private
	#tag EndConstant

	#tag Constant, Name = PANEL_GENERAL, Type = Double, Dynamic = False, Default = \"0", Scope = Private
	#tag EndConstant

	#tag Constant, Name = PANEL_PROVIDERS, Type = Double, Dynamic = False, Default = \"1", Scope = Private
	#tag EndConstant

	#tag Constant, Name = PANEL_TOOLS, Type = Double, Dynamic = False, Default = \"2", Scope = Private
	#tag EndConstant


#tag EndWindowCode

#tag Events MyToolbar
	#tag Event
		Sub Pressed(item As DesktopToolbarItem)
		  PushToolbarButtonWithName(item.Caption)
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events CheckBoxExpandThinking
	#tag Event
		Sub ValueChanged()
		  /// Called when the expand thinking checkbox value changes.
		  /// Saves the preference immediately.
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.ExpandThinkingByDefault = CheckBoxExpandThinking.Value
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events CheckBoxExpandToolCalls
	#tag Event
		Sub ValueChanged()
		  /// Called when the expand tool calls checkbox value changes.
		  /// Saves the preference immediately.
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.ExpandToolCallsByDefault = CheckBoxExpandToolCalls.Value
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events CheckBoxAutoCompact
	#tag Event
		Sub ValueChanged()
		  /// Called when the auto-compact checkbox value changes.
		  /// Saves the preference immediately.
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.AutoCompactEnabled = CheckBoxAutoCompact.Value
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events TextFieldCompactThreshold
	#tag Event
		Sub TextChanged()
		  /// Called when the compaction threshold text changes.
		  /// Validates the input and saves if valid.
		  
		  If UpdatingControls Then Return
		  
		  // Validate the input is a number.
		  Var textValue As String = TextFieldCompactThreshold.Text.Trim
		  If textValue = "" Then Return
		  
		  Var percentValue As Integer = Val(textValue)
		  
		  // Clamp to valid range (MIN_COMPACT_THRESHOLD_PERCENT to 99).
		  If percentValue < MIN_COMPACT_THRESHOLD_PERCENT Then
		    percentValue = MIN_COMPACT_THRESHOLD_PERCENT
		  ElseIf percentValue > 99 Then
		    percentValue = 99
		  End If
		  
		  // Convert to 0.0-1.0 range and save.
		  App.Preferences.CompactionWarningThreshold = percentValue / 100.0
		  
		End Sub
	#tag EndEvent
	#tag Event
		Sub FocusLost()
		  /// Called when the text field loses focus.
		  /// Ensures the displayed value is valid.
		  
		  If UpdatingControls Then Return
		  
		  // Re-display the current saved value to ensure consistency.
		  Var thresholdPercent As Integer = Floor(App.Preferences.CompactionWarningThreshold * 100)
		  TextFieldCompactThreshold.Text = thresholdPercent.ToString
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events TextAreaSystemPrompt
	#tag Event
		Sub TextChanged()
		  /// Called when the system prompt text changes.
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.BaseSystemPrompt = TextAreaSystemPrompt.Text
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events PopupApiVersion
	#tag Event
		Sub SelectionChanged(item As DesktopMenuItem)
		  /// Called when the API version selection changes.
		  
		  #Pragma Unused item
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.ApiVersion = PopupApiVersion.SelectedRowIndex
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events PopupCommentStyle
	#tag Event
		Sub SelectionChanged(item As DesktopMenuItem)
		  /// Called when the comment style selection changes.
		  
		  #Pragma Unused item
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.CommentStyle = PopupCommentStyle.SelectedRowIndex
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events PopupMethodDocs
	#tag Event
		Sub SelectionChanged(item As DesktopMenuItem)
		  /// Called when the method docs selection changes.
		  
		  #Pragma Unused item
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.MethodDocs = PopupMethodDocs.SelectedRowIndex
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events TextAreaCustomInstructions
	#tag Event
		Sub TextChanged()
		  /// Called when the custom instructions text changes.
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.CustomInstructions = TextAreaCustomInstructions.Text
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events APIKey
	#tag Event
		Sub TextChanged()
		  /// Called when the API key text changes.
		  
		  SaveCurrentProviderSettings
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events MyProviders
	#tag Event
		Sub SelectionChanged()
		  /// Called when the selected provider changes.
		  
		  If UpdatingControls Then Return
		  
		  UpdateSelectedProviderControls
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events Endpoint
	#tag Event
		Sub TextChanged()
		  /// Called when the endpoint text changes.
		  
		  SaveCurrentProviderSettings
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events PopupModels
	#tag Event
		Sub SelectionChanged(item As DesktopMenuItem)
		  /// Called when the model selection changes.
		  
		  #Pragma Unused item
		  
		  SaveCurrentProviderSettings
		  
		  // Update the model capabilities warning label.
		  UpdateModelCapabilitiesLabel
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonRefreshModels
	#tag Event
		Sub Pressed()
		  /// Called when the Refresh Models button is pressed.
		  
		  Var provider As ModelProviderDetails = MyProviders.SelectedProvider
		  If provider = Nil Then Return
		  
		  // Show a busy cursor while refreshing.
		  Self.MouseCursor = System.Cursors.Wait
		  
		  RefreshModelsForProvider(provider)
		  
		  Self.MouseCursor = Nil
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events MaxContextLengthField
	#tag Event
		Sub TextChanged()
		  /// Called when the max context length text changes.
		  
		  SaveCurrentProviderSettings
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events CheckBoxDefaultProvider
	#tag Event
		Sub ValueChanged()
		  /// Called when the default provider checkbox value changes.
		  /// There must always be a default provider, so unchecking is not allowed.
		  
		  If UpdatingControls Then Return
		  
		  // If the user is trying to uncheck the default, prevent it.
		  If Not CheckBoxDefaultProvider.Value Then
		    // Check if this provider is currently the default.
		    Var provider As ModelProviderDetails = MyProviders.SelectedProvider
		    If provider <> Nil And provider.IsDefault Then
		      // Revert the change - there must always be a default.
		      UpdatingControls = True
		      CheckBoxDefaultProvider.Value = True
		      UpdatingControls = False
		      MessageBox("There must always be a default provider. Select a different provider as the default first.")
		      Return
		    End If
		  End If
		  
		  SaveCurrentProviderSettings
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events Button1
	#tag Event
		Sub Pressed()
		  /// Called when the Add button is pressed. Adds a new OpenAI-compatible provider.
		  
		  // Show the Add Provider dialog.
		  Var addDialog As New WinAddProvider
		  addDialog.ShowModal
		  
		  // Check if the user cancelled.
		  If addDialog.Cancelled Then Return
		  
		  Var providerName As String = addDialog.ProviderName
		  If providerName = "" Then Return
		  
		  // Check if a provider with this name already exists.
		  Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		  For Each p As ModelProviderDetails In providers
		    If p.Name = providerName Then
		      MessageBox("A provider with this name already exists.")
		      Return
		    End If
		  Next p
		  
		  // Create the new provider.
		  Var newProvider As New ModelProviderDetails( _
		  providerName, _
		  "", _
		  False, _
		  False, _
		  "", _
		  "")
		  
		  // Add to preferences.
		  providers.Add(newProvider)
		  App.Preferences.SetProviders(providers)
		  
		  // Refresh the listbox and select the new provider.
		  UpdateProvidersPanelControls
		  
		  // Select the newly added provider.
		  For i As Integer = 0 To MyProviders.LastRowIndex
		    Var tagVariant As Variant = MyProviders.RowTagAt(i)
		    If tagVariant IsA ModelProviderDetails Then
		      Var provider As ModelProviderDetails = tagVariant
		      If provider.Name = providerName Then
		        MyProviders.SelectedRowIndex = i
		        Exit
		      End If
		    End If
		  Next i
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events Button2
	#tag Event
		Sub Pressed()
		  /// Called when the Remove button is pressed. Removes the selected provider.
		  
		  Var provider As ModelProviderDetails = MyProviders.SelectedProvider
		  If provider = Nil Then Return
		  
		  // Don't allow removing built-in providers.
		  If provider.IsBuiltIn Then
		    MessageBox("Built-in providers cannot be removed.")
		    Return
		  End If
		  
		  // Confirm removal.
		  Var dialog As New MessageDialog
		  dialog.Title = "Remove Provider"
		  dialog.Message = "Are you sure you want to remove the provider """ + provider.Name + """?"
		  dialog.ActionButton.Caption = "Remove"
		  dialog.CancelButton.Visible = True
		  
		  Var result As MessageDialogButton = dialog.ShowModal
		  If result <> dialog.ActionButton Then
		    Return
		  End If
		  
		  // Remove from preferences.
		  Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		  For i As Integer = providers.LastIndex DownTo 0
		    If providers(i).Name = provider.Name Then
		      providers.RemoveAt(i)
		      Exit
		    End If
		  Next i
		  App.Preferences.SetProviders(providers)
		  
		  // Refresh the listbox.
		  UpdateProvidersPanelControls
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events MyTools
	#tag Event
		Sub SelectionChanged()
		  /// Called when the selected tool changes.
		  /// Update the edit button state based on the selected tool.
		  /// Also update the description textarea with the selected tool's description.
		  /// For child rows (MCP exposed tools), queries the MCP server for the description.
		  
		  UpdateEditToolButtonState
		  
		  // Check if a parent tool (DBTool) is selected.
		  Var tool As DBTool = MyTools.SelectedTool
		  If tool <> Nil Then
		    ToolDescription.Text = tool.Description
		    Return
		  End If
		  
		  // Check if a child row (MCP tool name) is selected.
		  Var toolName As String = MyTools.SelectedToolName
		  If toolName <> "" Then
		    // First try to get the description from MCPRegistry (cached).
		    Var description As String = MCPRegistry.GetToolDescriptionForName(toolName)
		    
		    If description = "" Then
		      // Not in cache - query the MCP server directly.
		      Var parentTool As DBTool = MyTools.ParentToolForRow(MyTools.SelectedRowIndex)
		      If parentTool <> Nil Then
		        Self.MouseCursor = System.Cursors.Wait
		        description = QueryMCPToolDescription(parentTool, toolName)
		        Self.MouseCursor = Nil
		      End If
		    End If
		    
		    If description <> "" Then
		      ToolDescription.Text = description
		    Else
		      ToolDescription.Text = "(No description available)"
		    End If
		    Return
		  End If
		  
		  // Nothing selected.
		  ToolDescription.Text = ""
		  
		End Sub
	#tag EndEvent
	#tag Event
		Sub ToolEnabledChanged(tool As DBTool)
		  /// Called when a tool's enabled state is toggled.
		  /// Refreshes the MCP registry so the change takes effect immediately.
		  
		  #Pragma Unused tool
		  
		  MCPRegistry.RefreshServersFromDatabase
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonAddTool
	#tag Event
		Sub Pressed()
		  /// Called when the Add MCP Server button is pressed.
		  
		  // Show the Add MCP Server dialog.
		  Var addDialog As New WinAddMCPServer
		  addDialog.ShowModal
		  
		  // Check if the user cancelled.
		  If addDialog.Cancelled Then Return
		  
		  Var serverName As String = addDialog.ServerName
		  Var command As String = addDialog.Command
		  Var arguments As String = addDialog.Arguments
		  Var description As String = addDialog.Description
		  
		  If serverName = "" Or command = "" Then Return
		  
		  // Check for duplicate names.
		  If DatabaseManager.ToolNameExists(serverName) Then
		    MessageBox("A tool with this name already exists. Please choose a different name.")
		    Return
		  End If
		  
		  // Add the server to the database.
		  If DatabaseManager.AddTool(serverName, command, description, arguments) Then
		    // Refresh the tools listbox and select the new server.
		    UpdateToolsPanelControls
		    
		    // Select the newly added server.
		    For i As Integer = 0 To MyTools.LastRowIndex
		      Var tagVariant As Variant = MyTools.RowTagAt(i)
		      If tagVariant IsA DBTool Then
		        Var server As DBTool = tagVariant
		        If server.Name = serverName Then
		          MyTools.SelectedRowIndex = i
		          Exit
		        End If
		      End If
		    Next i
		    
		    // Refresh the MCP registry so the new tool is available immediately.
		    MCPRegistry.RefreshServersFromDatabase
		  Else
		    MessageBox("Failed to add the MCP server.")
		  End If
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonEditTool
	#tag Event
		Sub Pressed()
		  /// Called when the Edit Tool button is pressed.
		  
		  Var tool As DBTool = MyTools.SelectedTool
		  If tool = Nil Then Return
		  
		  // Don't allow editing built-in tools.
		  If tool.BuiltIn Then
		    MessageBox("Built-in tools cannot be edited.")
		    Return
		  End If
		  
		  // Show the edit dialog.
		  Var editDialog As New WinEditMCPServer
		  editDialog.SetTool(tool)
		  editDialog.ShowModal
		  
		  // Handle the result.
		  If editDialog.Deleted Then
		    // Tool was deleted - refresh the list.
		    UpdateToolsPanelControls
		    
		    // Refresh the MCP registry so the deleted tool is removed immediately.
		    MCPRegistry.RefreshServersFromDatabase
		  ElseIf editDialog.Modified Then
		    // Tool was modified - refresh the list and reselect.
		    Var modifiedName As String = tool.Name
		    UpdateToolsPanelControls
		    
		    // Reselect the modified tool.
		    For i As Integer = 0 To MyTools.LastRowIndex
		      Var tagVariant As Variant = MyTools.RowTagAt(i)
		      If tagVariant IsA DBTool Then
		        Var t As DBTool = tagVariant
		        If t.Name = modifiedName Then
		          MyTools.SelectedRowIndex = i
		          Exit
		        End If
		      End If
		    Next i
		    
		    // Refresh the MCP registry so the modified tool settings take effect immediately.
		    MCPRegistry.RefreshServersFromDatabase
		  End If
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events LabelSystemPromptExplanation
	#tag Event
		Sub Opening()
		  Me.TextColor = Color.Gray
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events LabelCustomInstructionsExplanation
	#tag Event
		Sub Opening()
		  Me.TextColor = Color.Gray
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events LabelDescriptionExplanation
	#tag Event
		Sub Opening()
		  Me.TextColor = Color.Gray
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ColourListboxTheme
	#tag Event
		Sub ColourChanged(propertyKey As String, newColour As Color)
		  /// Called when a theme colour is changed in the listbox.
		  
		  If mWorkingTheme = Nil Then Return
		  
		  // Update the working theme with the new colour.
		  Select Case propertyKey
		  Case "BgPrimary"
		    mWorkingTheme.BgPrimary = newColour
		  Case "BgSecondary"
		    mWorkingTheme.BgSecondary = newColour
		  Case "BgTertiary"
		    mWorkingTheme.BgTertiary = newColour
		  Case "TextPrimary"
		    mWorkingTheme.TextPrimary = newColour
		  Case "TextSecondary"
		    mWorkingTheme.TextSecondary = newColour
		  Case "TextMuted"
		    mWorkingTheme.TextMuted = newColour
		  Case "Accent"
		    mWorkingTheme.Accent = newColour
		  Case "AiAccent"
		    mWorkingTheme.AiAccent = newColour
		  Case "ThinkingAccent"
		    mWorkingTheme.ThinkingAccent = newColour
		  Case "ToolAccent"
		    mWorkingTheme.ToolAccent = newColour
		  Case "Success"
		    mWorkingTheme.Success = newColour
		  Case "Failure"
		    mWorkingTheme.Failure = newColour
		  Case "BorderColor"
		    mWorkingTheme.BorderColor = newColour
		  Case "ButtonText"
		    mWorkingTheme.ButtonText = newColour
		  Case "InputBg"
		    mWorkingTheme.InputBg = newColour
		  End Select
		  
		  // Apply and save the changes.
		  ApplyThemeChanges
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ColourListboxSyntax
	#tag Event
		Sub ColourChanged(propertyKey As String, newColour As Color)
		  /// Called when a syntax highlighting colour is changed in the listbox.
		  
		  If mWorkingTheme = Nil Then Return
		  
		  // Update the working theme with the new colour.
		  Select Case propertyKey
		  Case "SyntaxComment"
		    mWorkingTheme.SyntaxComment = newColour
		  Case "SyntaxPunctuation"
		    mWorkingTheme.SyntaxPunctuation = newColour
		  Case "SyntaxNumber"
		    mWorkingTheme.SyntaxNumber = newColour
		  Case "SyntaxString"
		    mWorkingTheme.SyntaxString = newColour
		  Case "SyntaxOperator"
		    mWorkingTheme.SyntaxOperator = newColour
		  Case "SyntaxKeyword"
		    mWorkingTheme.SyntaxKeyword = newColour
		  Case "SyntaxFunction"
		    mWorkingTheme.SyntaxFunction = newColour
		  Case "SyntaxVariable"
		    mWorkingTheme.SyntaxVariable = newColour
		  End Select
		  
		  // Apply and save the changes.
		  ApplyThemeChanges
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events PopupMenuTheme
	#tag Event
		Sub SelectionChanged(item As DesktopMenuItem)
		  /// Called when the user selects a different theme from the popup.
		  
		  #Pragma Unused item
		  
		  If UpdatingControls Then Return
		  
		  Var selectedIndex As Integer = Me.SelectedRowIndex
		  If selectedIndex < 0 Then Return
		  
		  // Get the selected theme from the row tag.
		  Var tagVariant As Variant = Me.RowTagAt(selectedIndex)
		  If Not (tagVariant IsA Theme) Then Return
		  
		  Var selectedTheme As Theme = tagVariant
		  
		  // Clone for editing.
		  mWorkingTheme = selectedTheme.Clone
		  
		  // Apply the theme change.
		  ThemeManager.SetActiveTheme(selectedTheme)
		  
		  // Update button states.
		  UpdateThemeButtonStates
		  
		  // Refresh colour displays.
		  RefreshColourDisplays
		  
		  // Refresh font displays.
		  RefreshFontDisplays
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonRestoreDefaults
	#tag Event
		Sub Pressed()
		  /// Called when the Restore Defaults button is pressed.
		  /// Restores the current built-in theme to its default values.
		  
		  If mWorkingTheme = Nil Then Return
		  
		  // Check if the original theme is built-in by looking at the popup menu.
		  // We can't use mWorkingTheme.IsBuiltIn because clones always have IsBuiltIn = False.
		  Var selectedIndex As Integer = PopupMenuTheme.SelectedRowIndex
		  If selectedIndex < 0 Then Return
		  
		  Var tagVariant As Variant = PopupMenuTheme.RowTagAt(selectedIndex)
		  If Not (tagVariant IsA Theme) Then Return
		  
		  Var originalTheme As Theme = tagVariant
		  If Not originalTheme.IsBuiltIn Then Return
		  
		  // Clear any saved customizations for this preset theme.
		  App.Preferences.ClearPresetThemeOverride(mWorkingTheme.Name)
		  
		  // Clear the theme cache so we get fresh defaults.
		  ThemeManager.ClearCache
		  
		  // Now get the default theme (which will return true defaults since we cleared the override).
		  Var defaultTheme As Theme
		  If mWorkingTheme.Name = "Zotto Dark" Then
		    defaultTheme = ThemeManager.CreateDarkTheme
		  ElseIf mWorkingTheme.Name = "Zotto Light" Then
		    defaultTheme = ThemeManager.CreateLightTheme
		  Else
		    Return
		  End If
		  
		  // Copy all colour values from the default theme to the working theme.
		  mWorkingTheme.BgPrimary = defaultTheme.BgPrimary
		  mWorkingTheme.BgSecondary = defaultTheme.BgSecondary
		  mWorkingTheme.BgTertiary = defaultTheme.BgTertiary
		  mWorkingTheme.TextPrimary = defaultTheme.TextPrimary
		  mWorkingTheme.TextSecondary = defaultTheme.TextSecondary
		  mWorkingTheme.TextMuted = defaultTheme.TextMuted
		  mWorkingTheme.Accent = defaultTheme.Accent
		  mWorkingTheme.AiAccent = defaultTheme.AiAccent
		  mWorkingTheme.ThinkingAccent = defaultTheme.ThinkingAccent
		  mWorkingTheme.ToolAccent = defaultTheme.ToolAccent
		  mWorkingTheme.Success = defaultTheme.Success
		  mWorkingTheme.Failure = defaultTheme.Failure
		  mWorkingTheme.BorderColor = defaultTheme.BorderColor
		  mWorkingTheme.ButtonText = defaultTheme.ButtonText
		  mWorkingTheme.InputBg = defaultTheme.InputBg
		  mWorkingTheme.SyntaxComment = defaultTheme.SyntaxComment
		  mWorkingTheme.SyntaxPunctuation = defaultTheme.SyntaxPunctuation
		  mWorkingTheme.SyntaxNumber = defaultTheme.SyntaxNumber
		  mWorkingTheme.SyntaxString = defaultTheme.SyntaxString
		  mWorkingTheme.SyntaxOperator = defaultTheme.SyntaxOperator
		  mWorkingTheme.SyntaxKeyword = defaultTheme.SyntaxKeyword
		  mWorkingTheme.SyntaxFunction = defaultTheme.SyntaxFunction
		  mWorkingTheme.SyntaxVariable = defaultTheme.SyntaxVariable
		  
		  // Copy all font values from the default theme to the working theme.
		  mWorkingTheme.FontUIFamily = defaultTheme.FontUIFamily
		  mWorkingTheme.FontUISize = defaultTheme.FontUISize
		  mWorkingTheme.FontSmallUIFamily = defaultTheme.FontSmallUIFamily
		  mWorkingTheme.FontSmallUISize = defaultTheme.FontSmallUISize
		  mWorkingTheme.FontConversationFamily = defaultTheme.FontConversationFamily
		  mWorkingTheme.FontConversationSize = defaultTheme.FontConversationSize
		  mWorkingTheme.FontCodeFamily = defaultTheme.FontCodeFamily
		  mWorkingTheme.FontCodeSize = defaultTheme.FontCodeSize
		  
		  // Update the popup menu's row tag and text with the default theme.
		  // RowTextAt is read-only, so we must remove and re-add the row to update the text.
		  PopupMenuTheme.RemoveRowAt(selectedIndex)
		  PopupMenuTheme.AddRowAt(selectedIndex, mWorkingTheme.Name)
		  PopupMenuTheme.RowTagAt(selectedIndex) = defaultTheme
		  PopupMenuTheme.SelectedRowIndex = selectedIndex
		  
		  // Refresh the colour displays to show the restored values.
		  RefreshColourDisplays
		  
		  // Refresh the font displays to show the restored values.
		  RefreshFontDisplays
		  
		  // Apply the theme to update the chat window.
		  ThemeManager.SetActiveTheme(mWorkingTheme)
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonDeleteTheme
	#tag Event
		Sub Pressed()
		  /// Called when the Delete button is pressed.
		  /// Deletes the current custom theme (built-in themes cannot be deleted).
		  
		  If mWorkingTheme = Nil Then Return
		  
		  // Built-in themes cannot be deleted.
		  If mWorkingTheme.IsBuiltIn Then
		    MessageBox("Built-in themes cannot be deleted.")
		    Return
		  End If
		  
		  // Confirm deletion.
		  Var dlg As New MessageDialog
		  dlg.Title = "Delete Theme"
		  dlg.Message = "Are you sure you want to delete the theme """ + mWorkingTheme.Name + """?"
		  dlg.ActionButton.Caption = "Delete"
		  dlg.CancelButton.Visible = True
		  
		  If dlg.ShowModal <> dlg.ActionButton Then Return
		  
		  // Delete the theme.
		  If ThemeManager.DeleteCustomTheme(mWorkingTheme.Name) Then
		    // Refresh the panel (will select Dark theme as fallback).
		    UpdateAppearancePanelControls
		  Else
		    MessageBox("Failed to delete theme.")
		  End If
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonExportTheme
	#tag Event
		Sub Pressed()
		  /// Called when the Export button is pressed.
		  /// Opens a save dialog to export the current theme.
		  /// The filename chosen by the user becomes the theme name in the exported file.
		  
		  If mWorkingTheme = Nil Then Return
		  
		  Var dlg As New SaveFileDialog
		  dlg.Title = "Export Theme"
		  dlg.Filter = FileTypeGroup1.ZottoTheme
		  dlg.SuggestedFileName = "Custom " + mWorkingTheme.Name + ".zottotheme"
		  
		  Var file As FolderItem = dlg.ShowModal(Self)
		  If file = Nil Then Return
		  
		  // Extract the theme name from the filename (without extension).
		  Var themeName As String = file.Name
		  If themeName.Right(11).Lowercase = ".zottotheme" Then
		    themeName = themeName.Left(themeName.Length - 11)
		  End If
		  
		  // Create a copy of the theme with the user's chosen name.
		  Var exportTheme As Theme = mWorkingTheme.Clone
		  exportTheme.Name = themeName
		  
		  // Export the theme.
		  If Not ThemeManager.ExportTheme(exportTheme, file) Then
		    MessageBox("Failed to export theme.")
		  End If
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonImportTheme
	#tag Event
		Sub Pressed()
		  /// Called when the Import button is pressed.
		  /// Opens a file dialog to import a .zottotheme file.
		  
		  Var dlg As New OpenFileDialog
		  dlg.Title = "Import Theme"
		  dlg.Filter = FileTypeGroup1.ZottoTheme
		  
		  Var file As FolderItem = dlg.ShowModal(Self)
		  If file = Nil Then Return
		  
		  // Import the theme.
		  Var importedTheme As Theme = ThemeManager.ImportTheme(file)
		  If importedTheme = Nil Then
		    MessageBox("Failed to import theme. The file may be invalid.")
		    Return
		  End If
		  
		  // Check if a theme with this name already exists.
		  If ThemeManager.ThemeNameExists(importedTheme.Name) Then
		    // Try using the filename (without extension) as the theme name.
		    Var fileBaseName As String = file.Name
		    // Remove the .zottotheme extension if present.
		    If fileBaseName.Right(11).Lowercase = ".zottotheme" Then
		      fileBaseName = fileBaseName.Left(fileBaseName.Length - 11)
		    End If
		    
		    // Use the filename if it's different from the JSON name and doesn't conflict.
		    If fileBaseName <> importedTheme.Name And Not ThemeManager.ThemeNameExists(fileBaseName) Then
		      importedTheme.Name = fileBaseName
		    Else
		      // Both JSON name and filename conflict - append a number.
		      Var baseName As String = fileBaseName
		      Var counter As Integer = 2
		      While ThemeManager.ThemeNameExists(baseName + " (" + counter.ToString + ")")
		        counter = counter + 1
		      Wend
		      importedTheme.Name = baseName + " (" + counter.ToString + ")"
		    End If
		  End If
		  
		  // Save the imported theme.
		  ThemeManager.SaveCustomTheme(importedTheme)
		  
		  // Refresh the panel and select the new theme.
		  UpdateAppearancePanelControls
		  
		  // Select the imported theme.
		  For i As Integer = 0 To PopupMenuTheme.LastRowIndex
		    If PopupMenuTheme.RowTextAt(i) = importedTheme.Name Then
		      PopupMenuTheme.SelectedRowIndex = i
		      Exit
		    End If
		  Next i
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events CheckBoxAutomaticallySwitchAppearance
	#tag Event
		Sub ValueChanged()
		  /// Called when the automatic appearance switching checkbox value changes.
		  /// Saves the preference immediately and applies the appropriate theme if enabled.
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.AutoSwitchAppearance = CheckBoxAutomaticallySwitchAppearance.Value
		  
		  // If the user just enabled auto-switching, apply the appropriate theme immediately.
		  If CheckBoxAutomaticallySwitchAppearance.Value Then
		    Var targetThemeName As String
		    If Color.IsDarkMode Then
		      targetThemeName = "Zotto Dark"
		    Else
		      targetThemeName = "Zotto Light"
		    End If
		    
		    // Only switch if the current theme is different.
		    If App.Preferences.ActiveThemeName <> targetThemeName Then
		      Var themes() As Theme = ThemeManager.GetAllThemes
		      For Each t As Theme In themes
		        If t.Name = targetThemeName Then
		          ThemeManager.SetActiveTheme(t)
		          UpdateAppearancePanelControls
		          Exit
		        End If
		      Next t
		    End If
		  End If
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events LabelModelCapabilities
	#tag Event
		Sub Opening()
		  Me.TextColor = Color.LightGray
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonRestoreDefaultSystemPrompt
	#tag Event
		Sub Pressed()
		  /// Restores the system prompt to the default value.
		  
		  // Clear the custom value (empty string triggers the default fallback).
		  App.Preferences.BaseSystemPrompt = ""
		  
		  // Update the text area with the restored default.
		  TextAreaSystemPrompt.Text = App.Preferences.BaseSystemPrompt
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonRevealDBLocation
	#tag Event
		Sub Pressed()
		  /// Reveals the database file in the system file manager.
		  
		  If DatabaseManager.DatabaseFile = Nil Or Not DatabaseManager.DatabaseFile.Exists Then
		    Return
		  End If
		  
		  #If TargetMacOS Then
		    // Use "open -R" to reveal the file in Finder.
		    Var sh As New Shell
		    sh.Execute("open -R " + DatabaseManager.DatabaseFile.ShellPath)
		    
		  #ElseIf TargetWindows Then
		    // Use explorer /select to reveal the file in Explorer.
		    Var sh As New Shell
		    sh.Execute("explorer /select,""" + DatabaseManager.DatabaseFile.NativePath + """")
		    
		  #ElseIf TargetLinux Then
		    // Open the parent folder (Linux doesn't have a standard "reveal" command).
		    If DatabaseManager.DatabaseFile.Parent <> Nil Then
		      DatabaseManager.DatabaseFile.Parent.Open
		    End If
		    
		  #EndIf
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events CheckBoxCopyResponsesAsMarkdown
	#tag Event
		Sub ValueChanged()
		  /// Called when the auto-compact checkbox value changes.
		  /// Saves the preference immediately.
		  
		  If UpdatingControls Then Return
		  
		  App.Preferences.CopyResponsesAsMarkdown = CheckBoxCopyResponsesAsMarkdown.Value
		  
		  If App.WindowCount > 0 Then
		    For i As Integer = 0 To (App.WindowCount - 1)
		      If App.WindowAt(i) IsA WinChat Then
		        WinChat(App.WindowAt(i)).SetCopyResponsesAsMarkdown(App.Preferences.CopyResponsesAsMarkdown)
		      End If
		    Next
		  End If
		End Sub
	#tag EndEvent
#tag EndEvents
#tag ViewBehavior
	#tag ViewProperty
		Name="Name"
		Visible=true
		Group="ID"
		InitialValue=""
		Type="String"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Interfaces"
		Visible=true
		Group="ID"
		InitialValue=""
		Type="String"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Super"
		Visible=true
		Group="ID"
		InitialValue=""
		Type="String"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Width"
		Visible=true
		Group="Size"
		InitialValue="600"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Height"
		Visible=true
		Group="Size"
		InitialValue="400"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MinimumWidth"
		Visible=true
		Group="Size"
		InitialValue="64"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MinimumHeight"
		Visible=true
		Group="Size"
		InitialValue="64"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MaximumWidth"
		Visible=true
		Group="Size"
		InitialValue="32000"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MaximumHeight"
		Visible=true
		Group="Size"
		InitialValue="32000"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Type"
		Visible=true
		Group="Frame"
		InitialValue="0"
		Type="Types"
		EditorType="Enum"
		#tag EnumValues
			"0 - Document"
			"1 - Movable Modal"
			"2 - Modal Dialog"
			"3 - Floating Window"
			"4 - Plain Box"
			"5 - Shadowed Box"
			"6 - Rounded Window"
			"7 - Global Floating Window"
			"8 - Sheet Window"
			"9 - Modeless Dialog"
		#tag EndEnumValues
	#tag EndViewProperty
	#tag ViewProperty
		Name="Title"
		Visible=true
		Group="Frame"
		InitialValue="Untitled"
		Type="String"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasCloseButton"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasMaximizeButton"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasMinimizeButton"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasFullScreenButton"
		Visible=true
		Group="Frame"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasTitleBar"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Resizeable"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Composite"
		Visible=false
		Group="OS X (Carbon)"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MacProcID"
		Visible=false
		Group="OS X (Carbon)"
		InitialValue="0"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="FullScreen"
		Visible=true
		Group="Behavior"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="DefaultLocation"
		Visible=true
		Group="Behavior"
		InitialValue="2"
		Type="Locations"
		EditorType="Enum"
		#tag EnumValues
			"0 - Default"
			"1 - Parent Window"
			"2 - Main Screen"
			"3 - Parent Window Screen"
			"4 - Stagger"
		#tag EndEnumValues
	#tag EndViewProperty
	#tag ViewProperty
		Name="Visible"
		Visible=true
		Group="Behavior"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="ImplicitInstance"
		Visible=true
		Group="Window Behavior"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasBackgroundColor"
		Visible=true
		Group="Background"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="BackgroundColor"
		Visible=true
		Group="Background"
		InitialValue="&cFFFFFF"
		Type="ColorGroup"
		EditorType="ColorGroup"
	#tag EndViewProperty
	#tag ViewProperty
		Name="Backdrop"
		Visible=true
		Group="Background"
		InitialValue=""
		Type="Picture"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MenuBar"
		Visible=true
		Group="Menus"
		InitialValue=""
		Type="DesktopMenuBar"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MenuBarVisible"
		Visible=true
		Group="Deprecated"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
#tag EndViewBehavior
