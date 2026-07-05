#tag Class
Protected Class MCPToolResult
	#tag Method, Flags = &h0, Description = 4164642061206261736536342D656E636F64656420696D61676520746F2074686520726573756C742E
		Sub AddImage(base64Data As String, mimeType As String)
		  /// Add a base64-encoded image to the result.
		  
		  Var img As New LLMImage(base64Data, mimeType)
		  Images.Add(img)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 416464206120746578742063686E756B20746F2074686520726573756C742E
		Sub AddText(text As String)
		  /// Add a text chunk to the result.
		  
		  If text <> "" Then
		    If TextContent <> "" Then TextContent = TextContent + EndOfLine
		    TextContent = TextContent + text
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E
		Sub Constructor()
		  /// Constructor.
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662074686520726573756C7420636F6E7461696E73206F6E65206F72206D6F726520696D616765732E
		Function HasImages() As Boolean
		  /// Returns True if the result contains one or more images.
		  
		  Return Images.Count > 0
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320746865207465787420636F6E74656E74206F66207468697320726573756C742E2046616C6C6261636B20666F7220636F646520746861742065787065637473206120737472696E672E
		Function ToString() As String
		  /// Returns the text content of this result. Fallback for code that expects a string.
		  
		  Return TextContent
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Represents the result from an MCP tool call.
		
		MCP tools can return multiple content blocks including text and images.
		This class collects all content types into a single result object.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 416E79206261736536342D656E636F64656420696D6167657320696E2074686520726573756C742E
		Images() As LLMImage
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54727565206966207468652074686520746F6F6C2063616C6C206661696C656420284D4350206973457272726F72206669656C64292E
		IsError As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865207465787420636F6E74656E74206F662074686520726573756C742E
		TextContent As String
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
			Name="IsError"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TextContent"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
