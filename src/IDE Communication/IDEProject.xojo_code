#tag Class
Protected Class IDEProject
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D20696E6465783A2054686520302D626173656420696E646578206F662074686520776F726B737061636520696E20746865204944452E202D207469746C653A2054686520776F726B7370616365207469746C652E
		Sub Constructor(index As Integer, title As String)
		  /// Constructor.
		  /// - index: The 0-based index of the workspace in the IDE.
		  /// - title: The workspace title.
		  
		  Self.Index = index
		  Self.Title = title
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732061207573657220667269656E646C792074686520646973706C6179206E616D6520666F7220746869732070726F6A6563742E
		Function DisplayName() As String
		  /// Returns a user friendly the display name for this project.
		  
		  // If we have a title, use it.
		  If Self.Title <> "" Then
		    Return Self.Title
		  End If
		  
		  // If we have a shell path, extract the project name from it.
		  If Self.ShellPath <> "" Then
		    Var f As FolderItem
		    Try
		      f = New FolderItem(Self.ShellPath, FolderItem.PathModes.Native)
		      If f <> Nil And f.Exists Then
		        Return f.Name
		      End If
		    Catch e As RuntimeException
		      // Fall through to default.
		    End Try
		  End If
		  
		  // Fallback to the index.
		  Return "Project " + Str(Self.Index + 1)
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		A data class representing an open Xojo project in the Xojo IDE.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 54686520302D626173656420696E646578206F662074686520776F726B737061636520696E20746865204944452E
		Index As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 547275652069662074686973206973207468652063757272656E746C792073656C65637465642070726F6A65637420696E20746865204944452E
		IsSelected As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652066696C652073797374656D2070617468206F66207468652070726F6A6563742066696C652E204D6179206265207B454D5054597D206966207468652070726F6A65637420686173206E6F74206265656E2073617665642E
		ShellPath As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865207469746C65206F662074686520776F726B737061636520696E20746865204944452E
		Title As String
	#tag EndProperty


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
			InitialValue="-2147483648"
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
			Name="IsSelected"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ShellPath"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Title"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
