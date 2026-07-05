#tag Class
Protected Class ModelProviderDetails
	#tag Method, Flags = &h0
		Sub Constructor()
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Constructor(name As String, defaultModel As String, isDefault As Boolean, isBuiltIn As Boolean, endpoint As String = "", apiKey As String = "")
		  Self.Name = name
		  Self.DefaultModel = defaultModel
		  Self.IsDefault = isDefault
		  Self.IsBuiltIn = isBuiltIn
		  Self.Endpoint = endpoint
		  Self.APIKey = apiKey
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Shared Function FromDictionary(d As Dictionary) As ModelProviderDetails
		  If d = Nil Then
		    Raise New InvalidArgumentException("Cannot instantiate a ModelProviderDetail from a Nil dictionary.")
		  End If
		  
		  Var provider As New ModelProviderDetails
		  
		  If d.HasKey("apikey") Then
		    provider.APIKey = d.Value("apikey")
		  Else
		    Raise New InvalidArgumentException( _
		    "ModelProviderDetails.FromDictionary: The dictionary is missing the `apikey` key.")
		  End If
		  
		  If d.HasKey("defaultModel") Then
		    provider.DefaultModel = d.Value("defaultModel")
		  Else
		    Raise New InvalidArgumentException( _
		    "ModelProviderDetails.FromDictionary: The dictionary is missing the `defaultModel` key.")
		  End If
		  
		  If d.HasKey("endpoint") Then
		    provider.Endpoint = d.Value("endpoint")
		  Else
		    Raise New InvalidArgumentException( _
		    "ModelProviderDetails.FromDictionary: The dictionary is missing the `endpoint` key.")
		  End If
		  
		  If d.HasKey("isBuiltIn") Then
		    provider.IsBuiltIn = d.Value("isBuiltIn")
		  Else
		    Raise New InvalidArgumentException( _
		    "ModelProviderDetails.FromDictionary: The dictionary is missing the `isBuiltIn` key.")
		  End If
		  
		  If d.HasKey("isDefault") Then
		    provider.IsDefault = d.Value("isDefault")
		  Else
		    Raise New InvalidArgumentException( _
		    "ModelProviderDetails.FromDictionary: The dictionary is missing the `isDefault` key.")
		  End If
		  
		  If d.HasKey("name") Then
		    provider.Name = d.Value("name")
		  Else
		    Raise New InvalidArgumentException( _
		    "ModelProviderDetails.FromDictionary: The dictionary is missing the `name` key.")
		  End If

		  // Optional key - not present in older TOML files.
		  If d.HasKey("maxContextLength") Then
		    provider.MaxContextLength = d.Value("maxContextLength")
		  End If

		  Return provider
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320612064696374696F6E61727920726570726573656E746174696F6E206F662074686973206D6F64656C2070726F766964657220666F722073657269616C69736174696F6E2E
		Function ToDictionary() As Dictionary
		  /// Returns a dictionary representation of this model provider for serialisation.
		  
		  Var d As New Dictionary
		  
		  d.Value("apikey") = APIKey
		  d.Value("defaultModel") = DefaultModel
		  d.Value("endpoint") = Endpoint
		  d.Value("isBuiltIn") = IsBuiltIn
		  d.Value("isDefault") = IsDefault
		  d.Value("maxContextLength") = MaxContextLength
		  d.Value("name") = Name
		  
		  Return d
		  
		End Function
	#tag EndMethod


	#tag Property, Flags = &h0, Description = 54686520415049206B657920286F7074696F6E616C292E
		APIKey As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C20746F207573652066726F6D20746869732070726F76696465722E
		DefaultModel As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652041504920656E64706F696E742028696E636C7564696E6720706F7274206966206E6565646564292E20452E672E20687474703A2F2F6578616D706C652E636F6D3A313233342E
		Endpoint As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 49662054727565207468656E2074686973206973206F6E65206F6620746865206275696C742D696E2070726F7669646572732028652E672E20416E7468726F706963292E
		IsBuiltIn As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4D6178696D756D20636F6E74657874206C656E67746820746F207573652E203020756E6361707065642028757365206D6F64656C2064656661756C74292E
		MaxContextLength As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 547275652069662074686973206973207468652064656661756C742070726F766964657220746F2075736520666F72206E657720636F6E766572736174696F6E732E
		IsDefault As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652068756D616E2D7265616461626C65206E616D6520666F7220746869732070726F76696465722E
		Name As String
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
			Name="APIKey"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="DefaultModel"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Endpoint"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="IsBuiltIn"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="IsDefault"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MaxContextLength"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
