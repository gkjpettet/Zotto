#tag DesktopWindow
Begin DesktopWindow WinToolDebugger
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
   Height          =   600
   ImplicitInstance=   True
   MacProcID       =   0
   MaximumHeight   =   32000
   MaximumWidth    =   32000
   MenuBar         =   ""
   MenuBarVisible  =   False
   MinimumHeight   =   400
   MinimumWidth    =   600
   Resizeable      =   True
   Title           =   "Tool Debugger"
   Type            =   0
   Visible         =   True
   Width           =   800
   Begin DesktopLabel LabelTool
      AllowAutoDeactivate=   True
      Bold            =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   False
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   False
      LockTop         =   True
      Multiline       =   False
      Scope           =   2
      Selectable      =   False
      TabIndex        =   0
      TabPanelIndex   =   0
      TabStop         =   True
      Text            =   "Tool:"
      TextAlignment   =   0
      Tooltip         =   ""
      Top             =   20
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   100
   End
   Begin DesktopPopupMenu PopupMenuTool
      AllowAutoDeactivate=   True
      Bold            =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      InitialParent   =   ""
      InitialValue    =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   False
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   True
      LockTop         =   True
      Scope           =   2
      SelectedRowIndex=   -1
      TabIndex        =   1
      TabPanelIndex   =   0
      TabStop         =   True
      Tooltip         =   "Select a tool to test"
      Top             =   44
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   760
   End
   Begin DesktopLabel LabelDescTitle
      AllowAutoDeactivate=   True
      Bold            =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   False
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   False
      LockTop         =   True
      Multiline       =   False
      Scope           =   2
      Selectable      =   False
      TabIndex        =   2
      TabPanelIndex   =   0
      TabStop         =   True
      Text            =   "Description:"
      TextAlignment   =   0
      Tooltip         =   ""
      Top             =   76
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   100
   End
   Begin DesktopLabel LabelDescription
      AllowAutoDeactivate=   True
      Bold            =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   40
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   False
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   True
      LockTop         =   True
      Multiline       =   True
      Scope           =   2
      Selectable      =   False
      TabIndex        =   3
      TabPanelIndex   =   0
      TabStop         =   True
      Text            =   ""
      TextAlignment   =   0
      Tooltip         =   ""
      Top             =   96
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   760
   End
   Begin DesktopLabel LabelParamsTitle
      AllowAutoDeactivate=   True
      Bold            =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   False
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   False
      LockTop         =   True
      Multiline       =   False
      Scope           =   2
      Selectable      =   False
      TabIndex        =   4
      TabPanelIndex   =   0
      TabStop         =   True
      Text            =   "Parameters:"
      TextAlignment   =   0
      Tooltip         =   ""
      Top             =   148
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   100
   End
   Begin DesktopListBox ListBoxParameters
      AllowAutoDeactivate=   True
      AllowAutoHideScrollbars=   True
      AllowExpandableRows=   False
      AllowFocusRing  =   True
      AllowResizableColumns=   True
      AllowRowDragging=   False
      AllowRowReordering=   False
      Bold            =   False
      ColumnCount     =   4
      ColumnWidths    =   "150,80,80,*"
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
      Height          =   150
      Index           =   -2147483648
      InitialParent   =   ""
      InitialValue    =   "Name	Type	Required	Value"
      Italic          =   False
      Left            =   20
      LockBottom      =   False
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   True
      LockTop         =   True
      RequiresSelection=   False
      RowSelectionType=   0
      Scope           =   2
      TabIndex        =   5
      TabPanelIndex   =   0
      TabStop         =   True
      Tooltip         =   "Double-click the Value cell to edit parameter values"
      Top             =   168
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   760
      _ScrollOffset   =   0
      _ScrollWidth    =   -1
   End
   Begin DesktopLabel LabelOutputTitle
      AllowAutoDeactivate=   True
      Bold            =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   False
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   False
      LockTop         =   True
      Multiline       =   False
      Scope           =   2
      Selectable      =   False
      TabIndex        =   6
      TabPanelIndex   =   0
      TabStop         =   True
      Text            =   "Output:"
      TextAlignment   =   0
      Tooltip         =   ""
      Top             =   330
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   100
   End
   Begin DesktopTextArea TextAreaOutput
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
      HasHorizontalScrollbar=   True
      HasVerticalScrollbar=   True
      Height          =   200
      HideSelection   =   True
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   20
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
      Scope           =   2
      TabIndex        =   7
      TabPanelIndex   =   0
      TabStop         =   True
      Text            =   ""
      TextAlignment   =   0
      Tooltip         =   ""
      Top             =   350
      Transparent     =   False
      Underline       =   False
      UnicodeMode     =   1
      ValidationMask  =   ""
      Visible         =   True
      Width           =   760
   End
   Begin DesktopButton ButtonExecute
      AllowAutoDeactivate=   True
      Bold            =   False
      Cancel          =   False
      Caption         =   "Execute"
      Default         =   True
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   700
      LockBottom      =   True
      LockedInPosition=   False
      LockLeft        =   False
      LockRight       =   True
      LockTop         =   False
      MacButtonStyle  =   0
      Scope           =   2
      TabIndex        =   8
      TabPanelIndex   =   0
      TabStop         =   True
      Tooltip         =   "Execute the selected tool with the provided parameters"
      Top             =   560
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   80
   End
   Begin DesktopLabel LabelStatus
      AllowAutoDeactivate=   True
      Bold            =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      InitialParent   =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   True
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   False
      LockTop         =   False
      Multiline       =   False
      Scope           =   2
      Selectable      =   False
      TabIndex        =   9
      TabPanelIndex   =   0
      TabStop         =   True
      Text            =   "Ready"
      TextAlignment   =   0
      Tooltip         =   ""
      Top             =   560
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   400
   End
End
#tag EndDesktopWindow

#tag WindowCode
	#tag Event
		Sub Opening()
		  /// Populate the tool selector with available tools.
		  
		  mTools = MCPRegistry.AvailableTools
		  
		  For Each tool As LLMTool In mTools
		    PopupMenuTool.AddRow(tool.Name)
		  Next
		  
		  // Select first tool if available.
		  If mTools.Count > 0 Then
		    PopupMenuTool.SelectedRowIndex = 0
		  End If
		  
		  LabelStatus.Text = "Ready"
		  
		End Sub
	#tag EndEvent


	#tag Method, Flags = &h21, Description = 4275696C64732061204A534F4E4974656D2066726F6D207468652063757272656E7420706172616D657465722076616C75657320696E20746865206C697374626F782E
		Private Function BuildArgumentsFromList() As JSONItem
		  /// Builds a JSONItem from the current parameter values in the listbox.
		  
		  Var json As New JSONItem
		  
		  For row As Integer = 0 To ListBoxParameters.RowCount - 1
		    Var paramName As String = ListBoxParameters.CellTextAt(row, 0)
		    Var paramType As String = ListBoxParameters.CellTextAt(row, 1)
		    Var paramValue As String = ListBoxParameters.CellTextAt(row, 3).Trim
		    
		    // Skip empty values.
		    If paramValue = "" Then Continue
		    
		    // Convert value based on type.
		    Select Case paramType
		    Case "string"
		      json.Value(paramName) = paramValue
		    Case "number"
		      json.Value(paramName) = Val(paramValue)
		    Case "boolean"
		      json.Value(paramName) = (paramValue.Lowercase = "true" Or paramValue = "1")
		    Case "array"
		      Try
		        json.Value(paramName) = New JSONItem(paramValue)
		      Catch err As JSONException
		        // If not valid JSON array, wrap as single-element string array.
		        Var arr As New JSONItem
		        arr.Add(paramValue)
		        json.Value(paramName) = arr
		      End Try
		    Case "object"
		      Try
		        json.Value(paramName) = New JSONItem(paramValue)
		      Catch err As JSONException
		        // Invalid JSON object - use empty object.
		        json.Value(paramName) = New JSONItem
		      End Try
		    End Select
		  Next
		  
		  Return json
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 506F70756C6174657320746865206C697374626F7820776974682070617261D6D657465727320E66726F6D2074686520746F6F6C27732073636865E6D612
		Private Sub PopulateParametersList(inputSchema As JSONItem)
		  /// Populates the parameters listbox from the JSON schema.
		  
		  ListBoxParameters.RemoveAllRows
		  
		  If Not inputSchema.HasKey("properties") Then Return
		  
		  Var properties As JSONItem = inputSchema.Value("properties")
		  Var requiredArray As JSONItem
		  If inputSchema.HasKey("required") Then
		    requiredArray = inputSchema.Value("required")
		  Else
		    requiredArray = New JSONItem // Empty array.
		  End If
		  
		  // Build list of required parameter names.
		  Var requiredNames() As String
		  For i As Integer = 0 To requiredArray.Count - 1
		    requiredNames.Add(requiredArray.ValueAt(i))
		  Next
		  
		  // Add each parameter as a row.
		  For Each paramName As Variant In properties.Keys
		    Var paramNameStr As String = paramName.StringValue
		    Var propDef As JSONItem = properties.Child(paramNameStr)
		    Var paramType As String = propDef.Value("type")
		    Var isRequired As Boolean = (requiredNames.IndexOf(paramNameStr) >= 0)
		    
		    ListBoxParameters.AddRow(paramNameStr, paramType, If(isRequired, "Yes", "No"), "")
		    
		    // Make the Value column (column 3) editable.
		    ListBoxParameters.CellTypeAt(ListBoxParameters.LastAddedRowIndex, 3) = DesktopListBox.CellTypes.TextField
		  Next
		  
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21, Description = 43757272656E7420746F6F6C2773206E707574207363686E65E6D612
		Private mCurrentSchema As JSONItem
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 43616368652060666F7220617661696E6C61626C6520746F6F6C73
		Private mTools() As LLMTool
	#tag EndProperty


#tag EndWindowCode

#tag Events PopupMenuTool
	#tag Event
		Sub SelectionChanged(item As DesktopMenuItem)
		  /// Update description and parameters when tool selection changes.
		  
		  #Pragma Unused item
		  
		  If Me.SelectedRowIndex < 0 Then Return
		  
		  Var tool As LLMTool = mTools(Me.SelectedRowIndex)
		  
		  // Update description.
		  LabelDescription.Text = tool.Description
		  
		  // Get the JSON schema (what the LLM sees).
		  Var toolJson As JSONItem = tool.ToJSONForClaude
		  mCurrentSchema = toolJson.Value("input_schema")
		  
		  // Populate parameters listbox.
		  PopulateParametersList(mCurrentSchema)
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ListBoxParameters
	#tag Event
		Sub CellAction(row As Integer, column As Integer)
		  /// Called when user finishes editing a cell.
		  // No additional action needed - value is stored in the cell automatically.
		  
		  #Pragma Unused row
		  #Pragma Unused column
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events ButtonExecute
	#tag Event
		Sub Pressed()
		  /// Execute the selected tool with the provided arguments.
		  
		  If PopupMenuTool.SelectedRowIndex < 0 Then
		    LabelStatus.Text = "Error: No tool selected"
		    Return
		  End If
		  
		  Var tool As LLMTool = mTools(PopupMenuTool.SelectedRowIndex)
		  
		  // Build arguments from listbox.
		  Var arguments As JSONItem = BuildArgumentsFromList
		  
		  // Execute tool.
		  LabelStatus.Text = "Executing..."
		  TextAreaOutput.Text = ""
		  Self.Refresh
		  
		  Var result As MCPToolResult = MCPRegistry.ExecuteTool(tool.Name, arguments)
		  
		  // Display result.
		  If result.IsError Then
		    LabelStatus.Text = "Error"
		  Else
		    LabelStatus.Text = "Success"
		  End If
		  
		  TextAreaOutput.Text = result.TextContent
		  
		  // Note if images were returned.
		  If result.HasImages Then
		    TextAreaOutput.Text = TextAreaOutput.Text + EndOfLine + EndOfLine + _
		    "[" + Str(result.Images.Count) + " image(s) returned - not displayed]"
		  End If
		  
		End Sub
	#tag EndEvent
#tag EndEvents
#tag ViewBehavior
	#tag ViewProperty
		Name="HasTitleBar"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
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
