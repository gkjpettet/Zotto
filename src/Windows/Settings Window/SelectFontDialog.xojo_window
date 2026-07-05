#tag DesktopWindow
Begin DesktopWindow SelectFontDialog
   Backdrop        =   0
   BackgroundColor =   &cFFFFFF
   Composite       =   False
   DefaultLocation =   2
   FullScreen      =   False
   HasBackgroundColor=   False
   HasCloseButton  =   True
   HasFullScreenButton=   False
   HasMaximizeButton=   False
   HasMinimizeButton=   False
   Height          =   400
   ImplicitInstance=   False
   MacProcID       =   0
   MaximumHeight   =   32000
   MaximumWidth    =   32000
   MenuBar         =   0
   MenuBarVisible  =   True
   MinimumHeight   =   300
   MinimumWidth    =   250
   Resizeable      =   True
   Title           =   "Select Font"
   Type            =   1
   Visible         =   True
   Width           =   300
   Begin DesktopListBox FontList
      AllowAutoDeactivate=   True
      AllowAutoHideScrollbars=   True
      AllowExpandableRows=   False
      AllowFocusRing  =   True
      AllowResizableColumns=   False
      AllowRowDragging=   False
      AllowRowReordering=   False
      Bold            =   False
      ColumnCount     =   1
      ColumnWidths    =   ""
      DefaultRowHeight=   -1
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
      Height          =   310
      Index           =   -2147483648
      InitialValue    =   ""
      Italic          =   False
      Left            =   20
      LockBottom      =   True
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   True
      LockTop         =   True
      RequiresSelection=   False
      RowSelectionType=   0
      Scope           =   2
      TabIndex        =   0
      TabPanelIndex   =   0
      TabStop         =   True
      Tooltip         =   ""
      Top             =   20
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   260
      _ScrollOffset   =   0
      _ScrollWidth    =   -1
   End
   Begin DesktopButton BtnCancel
      AllowAutoDeactivate=   True
      Bold            =   False
      Cancel          =   True
      Caption         =   "Cancel"
      Default         =   False
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      Italic          =   False
      Left            =   20
      LockBottom      =   True
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   False
      LockTop         =   False
      MacButtonStyle  =   0
      Scope           =   2
      TabIndex        =   1
      TabPanelIndex   =   0
      TabStop         =   True
      Tooltip         =   ""
      Top             =   350
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   80
   End
   Begin DesktopButton BtnSelect
      AllowAutoDeactivate=   True
      Bold            =   False
      Cancel          =   False
      Caption         =   "Select"
      Default         =   True
      Enabled         =   True
      FontName        =   "System"
      FontSize        =   0.0
      FontUnit        =   0
      Height          =   20
      Index           =   -2147483648
      Italic          =   False
      Left            =   200
      LockBottom      =   True
      LockedInPosition=   False
      LockLeft        =   False
      LockRight       =   True
      LockTop         =   False
      MacButtonStyle  =   0
      Scope           =   2
      TabIndex        =   2
      TabPanelIndex   =   0
      TabStop         =   True
      Tooltip         =   ""
      Top             =   350
      Transparent     =   False
      Underline       =   False
      Visible         =   True
      Width           =   80
   End
End
#tag EndDesktopWindow

#tag WindowCode
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722074686174207061737365732074686520666F6E74206C69737420616E642063757272656E746C792073656C6563746564696E6465782E
		Sub Constructor(fonts() As String, selectedIndex As Integer)
		  /// Constructor that passes the font list and currently selected index.

		  // Call the implicit super constructor first to initialize the window.
		  Super.Constructor

		  mFonts = fonts
		  mSelectedIndex = selectedIndex
		  mWasCancelled = True

		  // Populate the font list now that the window is initialized.
		  PopulateFontList

		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 506F70756C6174657320746865206C697374626F78207769746820666F6E74732E
		Private Sub PopulateFontList()
		  /// Populates the listbox with fonts.

		  // Clear any existing rows.
		  FontList.RemoveAllRows

		  // Add all fonts.
		  For Each fontName As String In mFonts
		    FontList.AddRow(fontName)
		  Next

		  // Select the current font.
		  If mSelectedIndex >= 0 And mSelectedIndex <= FontList.LastRowIndex Then
		    FontList.SelectedRowIndex = mSelectedIndex
		  End If

		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21, Description = 54686520617272617920666620666F6E7420666E616D65732E
		Private mFonts() As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520696E646578206F6620746865207365656C6563746564200666F6E742E
		Private mSelectedIndex As Integer
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5472756520696620746865207573657220636C69636B65642043616E63656C2E
		Private mWasCancelled As Boolean
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0, Description = 546865207365656C6563746564020666F6E74206E616D652E
		#tag Getter
			Get
			  If mSelectedIndex >= 0 And mSelectedIndex <= mFonts.LastIndex Then
			    Return mFonts(mSelectedIndex)
			  Else
			    Return ""
			  End If

			End Get
		#tag EndGetter
		SelectedFont As String
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 5472756520696620746865207573657220636C69636B65642043616E63656C2E
		#tag Getter
			Get
			  Return mWasCancelled

			End Get
		#tag EndGetter
		WasCancelled As Boolean
	#tag EndComputedProperty


#tag EndWindowCode

#tag Events FontList
	#tag Event
		Sub DoublePressed()
		  // Double-click selects the font and closes.
		  If Me.SelectedRowIndex >= 0 Then
		    mSelectedIndex = Me.SelectedRowIndex
		    mWasCancelled = False
		    Self.Close
		  End If

		End Sub
	#tag EndEvent
	#tag Event
		Function PaintCellText(g As Graphics, row As Integer, column As Integer, x As Integer, y As Integer) As Boolean
		  /// Paints each row using the actual font for preview.

		  #Pragma Unused column

		  If row < 0 Or row > Me.LastRowIndex Then Return False

		  Var fontName As String = Me.CellTextAt(row, 0)

		  // Save original settings.
		  Var originalFont As String = g.FontName

		  // Try to use the actual font.
		  g.FontName = fontName

		  // Use system-appropriate text color for dark/light mode support.
		  g.DrawingColor = If(Me.SelectedRowIndex = row, Color.SelectedTextColor, Color.TextColor)
		  g.DrawText(fontName, x, y)

		  // Restore original font.
		  g.FontName = originalFont

		  Return True

		End Function
	#tag EndEvent
#tag EndEvents
#tag Events BtnCancel
	#tag Event
		Sub Pressed()
		  mWasCancelled = True
		  Self.Close

		End Sub
	#tag EndEvent
#tag EndEvents
#tag Events BtnSelect
	#tag Event
		Sub Pressed()
		  If FontList.SelectedRowIndex >= 0 Then
		    mSelectedIndex = FontList.SelectedRowIndex
		    mWasCancelled = False
		  End If
		  Self.Close

		End Sub
	#tag EndEvent
#tag EndEvents
