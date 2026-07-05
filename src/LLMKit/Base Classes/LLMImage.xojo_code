#tag Class
Protected Class LLMImage
	#tag Method, Flags = &h0, Description = 52657475726E7320746865206261736536342D656E636F64656420696D61676520646174612E
		Function Base64Data() As String
		  /// Returns the base64-encoded image data.
		  
		  Return mBase64Data
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722066726F6D2062617365363420737472696E672E202D206261736536343A20546865206261736536342D656E636F64656420696D61676520646174612E202D20666F726D61743A204F7074696F6E616C20666F726D6174206964656E7469666965722E
		Sub Constructor(base64 As String, Optional format As String = "")
		  /// Constructor from base64 string.
		  /// - base64: The base64-encoded image data.
		  /// - format: Optional format identifier.
		  
		  mBase64Data = base64
		  Self.Format = format
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E6577204C4C4D496D6167652066726F6D20612066696C652E2052657475726E73204E696C206F6E206572726F722E202D20663A2054686520466F6C6465724974656D20706F696E74696E6720746F2074686520696D6167652066696C652E
		Shared Function FromFile(f As FolderItem) As LLMImage
		  /// Creates a new LLMImage from a file. Returns Nil on error.
		  /// - f: The FolderItem pointing to the image file.
		  
		  If f = Nil Or Not f.Exists Then Return Nil
		  
		  Try
		    Var stream As BinaryStream = BinaryStream.Open(f)
		    Var mb As MemoryBlock = stream.Read(stream.Length)
		    stream.Close
		    
		    Var base64 As String = EncodeBase64(mb, 0)
		    
		    // Get the file extension
		    Var imgFormat As String = ""
		    Var parts() As String = f.Name.Split(".")
		    If parts.Count > 1 Then
		      imgFormat = parts(parts.LastIndex).Lowercase
		    End If
		    
		    Return New LLMImage(base64, imgFormat)
		  Catch e As IOException
		    Return Nil
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E6577204C4C4D496D6167652066726F6D206120586F6A6F20506963747572652E202D207069633A20546865207069637475726520746F20656E636F64652E202D20666F726D61743A2054686520696D61676520666F726D61742028706E67206F72206A7067292E
		Shared Function FromPicture(pic As Picture, format As String = "png") As LLMImage
		  /// Creates a new LLMImage from a Xojo Picture.
		  /// - pic: The picture to encode.
		  /// - format: The image format (png or jpg).
		  
		  Var mb As MemoryBlock
		  
		  If format = "png" Then
		    mb = pic.ToData(Picture.Formats.PNG)
		  Else
		    mb = pic.ToData(Picture.Formats.JPEG, Picture.QualityHigh)
		  End If
		  
		  Var base64 As String = EncodeBase64(mb, 0)
		  Return New LLMImage(base64, format)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520646174612055524920737472696E6720666F72207468697320696D6167652E20466F726D61743A20646174613A696D6167652F3C666F726D61743E3B6261736536342C3C646174613E
		Function ToDataURI() As String
		  /// Returns the data URI string for this image.
		  /// Format: data:image/<format>;base64,<data>
		  
		  Var mimeType As String = "image/png"
		  Select Case Format.Lowercase
		  Case "jpg", "jpeg"
		    mimeType = "image/jpeg"
		  Case "gif"
		    mimeType = "image/gif"
		  Case "webp"
		    mimeType = "image/webp"
		  Case "png"
		    mimeType = "image/png"
		  End Select
		  
		  Return "data:" + mimeType + ";base64," + Base64Data
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Represents an image to be sent to a multimodal model.
		Provides both raw base64 data and data URI formats.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865206F726967696E616C20666F726D61742028706E672C206A70672C20657463292E204F7074696F6E616C2E
		Format As String
	#tag EndProperty

	#tag Property, Flags = &h1, Description = 546865206261736536342D656E636F64656420696D61676520646174612E
		Protected mBase64Data As String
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
			Name="Format"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
