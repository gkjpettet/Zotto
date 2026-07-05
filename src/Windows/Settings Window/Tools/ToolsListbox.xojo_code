#tag Class
Protected Class ToolsListbox
Inherits DesktopListBox
Implements NotificationListener
	#tag Event
		Function MouseDown(x As Integer, y As Integer) As Boolean
		  /// Handle clicks on the toggle switch to enable/disable the server.
		  /// Child rows (MCP tool names) do not respond to toggle switch clicks.
		  /// Clicks on the disclosure triangle area are passed through for expand/collapse.

		  // Determine which row was clicked.
		  Var clickedRow As Integer = Self.RowFromXY(x, y)
		  If clickedRow < 0 Or clickedRow > Self.LastRowIndex Then Return False

		  // Get the row data to determine if this is a parent or child row.
		  Var tagVariant As Variant = Self.RowTagAt(clickedRow)

		  // Child rows (String tags) don't have toggle switches.
		  If tagVariant.Type = Variant.TypeString Then Return False

		  // Only parent rows (DBTool) have toggle switches.
		  If Not (tagVariant IsA DBTool) Then Return False

		  // For expandable rows, check if the click is in the disclosure triangle area.
		  // If so, let Xojo handle the expand/collapse.
		  If Self.RowExpandableAt(clickedRow) Then
		    If x < DISCLOSURE_AREA_WIDTH Then
		      Return False // Let Xojo handle disclosure click.
		    End If
		  End If

		  // Calculate switch position.
		  // In PaintCellText, we draw at SWITCH_LEFT_MARGIN within the cell's graphics context.
		  // For expandable rows, the cell starts after the disclosure triangle, so in listbox
		  // coordinates the switch appears at DISCLOSURE_AREA_WIDTH + SWITCH_LEFT_MARGIN.
		  Var switchLeft As Double = SWITCH_LEFT_MARGIN
		  If Self.RowExpandableAt(clickedRow) Then
		    switchLeft = switchLeft + DISCLOSURE_AREA_WIDTH
		  End If
		  Var switchRight As Double = switchLeft + SWITCH_WIDTH

		  // Check if the click is within the toggle switch bounds.
		  If x >= switchLeft And x <= switchRight Then
		    // Toggle was clicked.
		    Var tool As DBTool = tagVariant

		    // Toggle the enabled state.
		    tool.Enabled = Not tool.Enabled

		    // Update the database.
		    Call DatabaseManager.SetToolServerEnabled(tool.ID, tool.Enabled)

		    // Refresh the listbox to show the updated toggle state.
		    Self.Refresh

		    // Notify listeners.
		    RaiseEvent ToolEnabledChanged(tool)

		    Return True // We handled the click.
		  End If

		  Return False // Let default handling occur.

		End Function
	#tag EndEvent

	#tag Event
		Sub Opening()
		  /// Register for appearance change notifications.

		  Self.ListenForKey(Notifications.APPEARANCE_CHANGED)

		End Sub
	#tag EndEvent

	#tag Event
		Sub RowExpanded(row As Integer)
		  /// Called when an expandable row is expanded.
		  /// Populates child rows with the MCP server's tool names.
		  /// Child rows are inserted immediately after the parent row.

		  Var tagVariant As Variant = Self.RowTagAt(row)
		  If Not (tagVariant IsA DBTool) Then Return

		  Var tool As DBTool = tagVariant

		  // Insert each tool name as a child row, right after the parent row.
		  Var insertIndex As Integer = row + 1
		  For Each toolName As String In tool.ToolNames
		    Self.AddRowAt(insertIndex, toolName)
		    Self.RowTagAt(insertIndex) = toolName
		    insertIndex = insertIndex + 1
		  Next toolName

		End Sub
	#tag EndEvent

	#tag Event
		Sub RowCollapsed(row As Integer)
		  /// Called when an expandable row is collapsed.
		  /// Removes the child rows that were added in RowExpanded.

		  // Remove child rows (those with String tags) that immediately follow this parent row.
		  // Keep removing the row at (row + 1) as long as it's a child row.
		  While row + 1 <= Self.LastRowIndex
		    Var tagVariant As Variant = Self.RowTagAt(row + 1)
		    If tagVariant.Type = Variant.TypeString Then
		      Self.RemoveRowAt(row + 1)
		    Else
		      Exit // Hit another parent row (DBTool), stop removing.
		    End If
		  Wend

		End Sub
	#tag EndEvent

	#tag Event
		Function PaintCellBackground(g as Graphics, row as Integer, column as Integer) As Boolean
		  /// Custom background painting to draw a selection highlight.
		  /// Xojo's built-in selection highlight does not render reliably on Windows,
		  /// so we draw our own to ensure visibility on all platforms.

		  #Pragma Unused column

		  If row = Self.SelectedRowIndex Then
		    g.DrawingColor = Color.HighlightColor
		    g.FillRectangle(0, 0, g.Width, g.Height)
		    Return True
		  End If

		  Return False

		End Function
	#tag EndEvent

	#tag Event
		Function PaintCellText(g as Graphics, row as Integer, column as Integer, x as Integer, y as Integer) As Boolean
		  /// Custom painting to draw the toggle switch, server name, and lock icon.
		  /// Drawing in PaintCellText ensures we paint on top of the selection highlight.
		  /// Child rows (exposed MCP tools) are painted without toggle switch or lock icon.
		  /// Expandable rows have the toggle switch positioned after the disclosure triangle.

		  #Pragma Unused column
		  #Pragma Unused x

		  // Validate row index.
		  If row < 0 Or row > Self.LastRowIndex Then Return False

		  // Get the data for this row.
		  Var tagVariant As Variant = Self.RowTagAt(row)

		  // Check if this is a child row (MCP tool name - stored as String).
		  If tagVariant.Type = Variant.TypeString Then
		    // This is a child row - just draw the tool name.
		    Var toolName As String = tagVariant.StringValue

		    // Draw the tool name using system colors for proper light/dark mode support.
		    g.DrawingColor = If(Self.SelectedRowIndex = row, Color.SelectedTextColor, Color.TextColor)
		    g.DrawText(toolName, CHILD_ROW_LEFT_MARGIN, y)

		    Return True
		  End If

		  // This is a parent row (DBTool).
		  If Not (tagVariant IsA DBTool) Then Return False

		  Var tool As DBTool = tagVariant

		  // ----- Draw the toggle switch -----
		  // Note: For expandable rows, Xojo's graphics context is already offset past the
		  // disclosure triangle, so we don't need to add DISCLOSURE_AREA_WIDTH here.

		  // Calculate switch position (vertically centered in the row).
		  Var switchX As Double = SWITCH_LEFT_MARGIN
		  Var switchY As Double = (g.Height - SWITCH_HEIGHT) / 2

		  // Draw the switch track (rounded rectangle background).
		  If tool.Enabled Then
		    g.DrawingColor = SWITCH_TRACK_ON_COLOR
		  Else
		    g.DrawingColor = SWITCH_TRACK_OFF_COLOR
		  End If

		  // Draw rounded rectangle for track.
		  g.FillRoundRectangle(switchX, switchY, SWITCH_WIDTH, SWITCH_HEIGHT, SWITCH_HEIGHT, SWITCH_HEIGHT)

		  // Draw the switch knob (circle).
		  g.DrawingColor = SWITCH_KNOB_COLOR

		  Var knobDiameter As Double = SWITCH_HEIGHT - 4
		  Var knobY As Double = switchY + 2

		  Var knobX As Double
		  If tool.Enabled Then
		    // Knob on the right side when enabled.
		    knobX = switchX + SWITCH_WIDTH - knobDiameter - 2
		  Else
		    // Knob on the left side when disabled.
		    knobX = switchX + 2
		  End If

		  g.FillOval(knobX, knobY, knobDiameter, knobDiameter)

		  // ----- Draw the server name -----

		  // Calculate text position (offset to the right of the switch).
		  Var textX As Double = SWITCH_LEFT_MARGIN + SWITCH_WIDTH + SWITCH_TEXT_GAP

		  // Draw the server name using system colors for proper light/dark mode support.
		  g.DrawingColor = If(Self.SelectedRowIndex = row, Color.SelectedTextColor, Color.TextColor)
		  g.DrawText(tool.Name, textX, y)

		  // ----- Draw the lock icon for built-in servers -----

		  If Not tool.CanDelete Then
		    // Choose the appropriate lock icon based on dark/light mode.
		    // Use the dark (lighter) icon when selected for better visibility against the selection highlight.
		    Var isSelected As Boolean = (Self.SelectedRowIndex = row)
		    Var lockIcon As Picture = If(Color.IsDarkMode Or isSelected, settings_tools_lock_dark, settings_tools_lock_light)

		    If lockIcon <> Nil Then
		      Var rightMargin As Double = 10
		      // Position the lock on the right side, vertically centered.
		      Var lockX As Double = g.Width - lockIcon.Width - rightMargin
		      Var lockY As Double = (g.Height - lockIcon.Height) / 2
		      g.DrawPicture(lockIcon, lockX, lockY)
		    End If
		  End If

		  Return True // We handled the painting.

		End Function
	#tag EndEvent

	#tag Event
		Sub SelectionChanged()
		  /// Raised when the selection changes.
		  /// Notify the parent window to update the controls.
		  
		  RaiseEvent SelectionChanged
		  
		End Sub
	#tag EndEvent


	#tag Method, Flags = &h21, Description = 48616E646C6573206E6F74696669636174696F6E732066726F6D20746865204E6F74696669636174696F6E43656E7472652E
		Private Sub NotificationReceived(n As Notification)
		  /// Handles notifications from the NotificationCentre.
		  /// Part of the NotificationListener interface.
		  
		  Select Case n.Key
		  Case Notifications.APPEARANCE_CHANGED
		    // Refresh the listbox to redraw with the correct lock icon.
		    Self.Refresh
		  End Select
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520706172656E74204442546F6F6C20666F722074686520676976656E2063686C696420726F772C206F72204E696C206966206E6F7420666F756E642E
		Function ParentToolForRow(row As Integer) As DBTool
		  /// Returns the parent DBTool for the given child row, or Nil if not found.
		  /// Walks backwards from the given row to find the parent (first DBTool row).

		  If row < 0 Or row > Self.LastRowIndex Then Return Nil

		  // Walk backwards to find the parent row.
		  For i As Integer = row - 1 DownTo 0
		    Var tagVariant As Variant = Self.RowTagAt(i)
		    If tagVariant IsA DBTool Then
		      Return tagVariant
		    End If
		  Next i

		  Return Nil

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520746F6F6C206E616D65206174207468652063757272656E746C792073656C656374656420726F77206966206974277320612063686C696420726F772C206F7220616E20656D70747920737472696E67206F74686572776973652E
		Function SelectedToolName() As String
		  /// Returns the tool name at the currently selected row if it's a child row,
		  /// or an empty string otherwise.

		  If Self.SelectedRowIndex < 0 Then Return ""

		  Var tagVariant As Variant = Self.RowTagAt(Self.SelectedRowIndex)

		  // Child rows have String tags.
		  If tagVariant.Type = Variant.TypeString Then
		    Return tagVariant.StringValue
		  End If

		  Return ""

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320746865204442546F6F6C206174207468652063757272656E746C792073656C656374656420726F77206F72204E696C206966206E6F6E652073656C656374656420286F7220696620612063686C696420726F772069732073656C6563746564292E
		Function SelectedTool() As DBTool
		  /// Returns the DBTool at the currently selected row or Nil if none selected
		  /// (or if a child row is selected).

		  If Self.SelectedRowIndex < 0 Then Return Nil

		  Var tagVariant As Variant = Self.RowTagAt(Self.SelectedRowIndex)

		  // Child rows have String tags, not DBTool objects.
		  If tagVariant IsA DBTool Then
		    Return tagVariant
		  End If

		  Return Nil

		End Function
	#tag EndMethod


	#tag Hook, Flags = &h0, Description = 52616973656420776865207468652073656C656374696F6E206368616E6765732E
		Event SelectionChanged()
	#tag EndHook

	#tag Hook, Flags = &h0, Description = 5261697365642077686120612073657276657227732022656E61626C6564222073746174757320686173206368616E6765642E
		Event ToolEnabledChanged(tool As DBTool)
	#tag EndHook


	#tag Constant, Name = SWITCH_HEIGHT, Type = Double, Dynamic = False, Default = \"18", Scope = Private, Description = 486569676874206F662074686520746F67676C6520737769746368206F76616C2E
	#tag EndConstant

	#tag Constant, Name = SWITCH_KNOB_COLOR, Type = Color, Dynamic = False, Default = \"&cFFFFFF", Scope = Private, Description = 436F6C6F7572206F662074686520746F67676C6520737769746368206B6E6F622E
	#tag EndConstant

	#tag Constant, Name = SWITCH_LEFT_MARGIN, Type = Double, Dynamic = False, Default = \"8", Scope = Private, Description = 4C656674206D617267696E20666F722074686520746F67676C6520737769746368206672726F6D20746865206C65667420656467652E
	#tag EndConstant

	#tag Constant, Name = SWITCH_TEXT_GAP, Type = Double, Dynamic = False, Default = \"10", Scope = Private, Description = 476170206265747765656E2074686520746F67676C6520737769746368206161746E6420746865207465787420696E20706978656C732E
	#tag EndConstant

	#tag Constant, Name = SWITCH_TRACK_OFF_COLOR, Type = Color, Dynamic = False, Default = \"&cCCCCCC", Scope = Private, Description = 436F6C6F7572206F662074686520746F67676C6520737769746368207472726163206B207768656E206F66662E
	#tag EndConstant

	#tag Constant, Name = SWITCH_TRACK_ON_COLOR, Type = Color, Dynamic = False, Default = \"&c34C759", Scope = Private, Description = 436F6C6F7572206F662074686520746F67676C6520737769746368207472616163206B207768656E206F6E2028677265656E292E
	#tag EndConstant

	#tag Constant, Name = SWITCH_WIDTH, Type = Double, Dynamic = False, Default = \"36", Scope = Private, Description = 5769647468206F662074686520746F67676C65207377697463682E
	#tag EndConstant

	#tag Constant, Name = CHILD_ROW_LEFT_MARGIN, Type = Double, Dynamic = False, Default = \"8", Scope = Private, Description = 4C656674206D617267696E20666F72206368696C6420726F77732028746F6F6C206E616D6573292E
	#tag EndConstant

	#tag Constant, Name = DISCLOSURE_AREA_WIDTH, Type = Double, Dynamic = False, Default = \"20", Scope = Private, Description = 576964746820696E20706978656C73206F6620746865206469736C636F73757265207472616E676C6520617265612E
	#tag EndConstant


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
			Name="Index"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="Integer"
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
			Name="Left"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Top"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Width"
			Visible=true
			Group="Position"
			InitialValue="100"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Height"
			Visible=true
			Group="Position"
			InitialValue="100"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockLeft"
			Visible=true
			Group="Position"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockTop"
			Visible=true
			Group="Position"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockRight"
			Visible=true
			Group="Position"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockBottom"
			Visible=true
			Group="Position"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TabIndex"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TabStop"
			Visible=true
			Group="Position"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowAutoDeactivate"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasBorder"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ColumnCount"
			Visible=true
			Group="Appearance"
			InitialValue="1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ColumnWidths"
			Visible=true
			Group="Appearance"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="DefaultRowHeight"
			Visible=true
			Group="Appearance"
			InitialValue="50"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Enabled"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="GridLineStyle"
			Visible=true
			Group="Appearance"
			InitialValue="1"
			Type="GridLineStyles"
			EditorType="Enum"
			#tag EnumValues
				"0 - None"
				"1 - Horizontal"
				"2 - Vertical"
				"3 - Both"
			#tag EndEnumValues
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasHeader"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HeadingIndex"
			Visible=true
			Group="Appearance"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Tooltip"
			Visible=true
			Group="Appearance"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="InitialValue"
			Visible=true
			Group="Appearance"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasHorizontalScrollbar"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasVerticalScrollbar"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="DropIndicatorVisible"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Transparent"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowFocusRing"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Visible"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowAutoHideScrollbars"
			Visible=true
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowResizableColumns"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowRowDragging"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowRowReordering"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowExpandableRows"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="RequiresSelection"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="RowSelectionType"
			Visible=true
			Group="Behavior"
			InitialValue="0"
			Type="RowSelectionTypes"
			EditorType="Enum"
			#tag EnumValues
				"0 - Single"
				"1 - Multiple"
			#tag EndEnumValues
		#tag EndViewProperty
		#tag ViewProperty
			Name="Bold"
			Visible=true
			Group="Font"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Italic"
			Visible=true
			Group="Font"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="FontName"
			Visible=true
			Group="Font"
			InitialValue="System"
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="FontSize"
			Visible=true
			Group="Font"
			InitialValue="0"
			Type="Single"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="FontUnit"
			Visible=true
			Group="Font"
			InitialValue="0"
			Type="FontUnits"
			EditorType="Enum"
			#tag EnumValues
				"0 - Default"
				"1 - Pixel"
				"2 - Point"
				"3 - Inch"
				"4 - Millimeter"
			#tag EndEnumValues
		#tag EndViewProperty
		#tag ViewProperty
			Name="Underline"
			Visible=true
			Group="Font"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TabPanelIndex"
			Visible=false
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="_ScrollOffset"
			Visible=false
			Group="Appearance"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="_ScrollWidth"
			Visible=false
			Group="Appearance"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
