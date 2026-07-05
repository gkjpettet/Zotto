#tag Class
Protected Class LLMTool
	#tag Method, Flags = &h0, Description = 4164647320616E206F7074696F6E616C20626F6F6C65616E20706172616D6574657220776974682064656661756C742E202D206E616D653A2054686520706172616D65746572206E616D652E202D20706172616D547970653A2054686520706172616D657465722074797065202873686F756C642062652022626F6F6C65616E22292E202D206465736372697074696F6E3A20576861742074686520706172616D6574657220697320666F722E202D2064656661756C7456616C75653A205468652064656661756C7420626F6F6C65616E2076616C75652E
		Sub AddBooleanParameter(name As String, paramType As String, description As String, defaultValue As Boolean)
		  /// Adds an optional boolean parameter with default.
		  /// - name: The parameter name.
		  /// - paramType: The parameter type (should be "boolean").
		  /// - description: What the parameter is for.
		  /// - defaultValue: The default boolean value.
		  
		  Var param As New LLMToolParameter(name, paramType, description, False)
		  param.DefaultValue = defaultValue
		  Parameters.Add(param)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4164647320616E206F7074696F6E616C206E756D6572696320706172616D65746572207769746820612064656661756C742076616C75652E202D206E616D653A2054686520706172616D65746572206E616D652E202D20706172616D547970653A2054686520706172616D657465722074797065202873686F756C6420626520226E756D62657222292E202D206465736372697074696F6E3A20576861742074686520706172616D6574657220697320666F722E202D2064656661756C7456616C75653A205468652064656661756C74206E756D657269632076616C75652E
		Sub AddNumberParameter(name As String, paramType As String, description As String, defaultValue As Double)
		  /// Adds an optional numeric parameter with a default value.
		  /// - name: The parameter name.
		  /// - paramType: The parameter type (should be "number").
		  /// - description: What the parameter is for.
		  /// - defaultValue: The default numeric value.
		  
		  Var param As New LLMToolParameter(name, paramType, description, False)
		  param.DefaultValue = defaultValue
		  Parameters.Add(param)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 41646473206120706172616D657465722077697468206E6F2064656661756C742E202D206E616D653A2054686520706172616D65746572206E616D652E202D20706172616D547970653A2054686520706172616D6574657220747970652028737472696E672C206E756D6265722C20626F6F6C65616E2C206F626A6563742C206172726179292E202D206465736372697074696F6E3A20576861742074686520706172616D6574657220697320666F722E202D2072657175697265643A20547275652069662074686973206973206120726571756972656420706172616D657465722E
		Sub AddParameter(name As String, paramType As String, description As String, required As Boolean)
		  /// Adds a parameter with no default.
		  /// - name: The parameter name.
		  /// - paramType: The parameter type (string, number, boolean, object, array).
		  /// - description: What the parameter is for.
		  /// - required: True if this is a required parameter.
		  
		  Var param As New LLMToolParameter(name, paramType, description, required)
		  Parameters.Add(param)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4164647320616E206F7074696F6E616C20737472696E6720706172616D65746572207769746820612064656661756C742076616C75652E202D206E616D653A2054686520706172616D65746572206E616D652E202D20706172616D547970653A2054686520706172616D657465722074797065202873686F756C642062652022737472696E6722292E202D206465736372697074696F6E3A20576861742074686520706172616D6574657220697320666F722E202D2064656661756C7456616C75653A205468652064656661756C7420737472696E672076616C75652E
		Sub AddStringParameter(name As String, paramType As String, description As String, defaultValue As String)
		  /// Adds an optional string parameter with a default value.
		  /// - name: The parameter name.
		  /// - paramType: The parameter type (should be "string").
		  /// - description: What the parameter is for.
		  /// - defaultValue: The default string value.
		  
		  Var param As New LLMToolParameter(name, paramType, description, False)
		  param.DefaultValue = defaultValue
		  Parameters.Add(param)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D206E616D653A2054686520746F6F6C206E616D6520287573656420666F7220696E766F636174696F6E292E202D206465736372697074696F6E3A20576861742074686520746F6F6C20646F65732E
		Sub Constructor(name As String, description As String)
		  /// Constructor.
		  /// - name: The tool name (used for invocation).
		  /// - description: What the tool does.
		  
		  Self.Name = name
		  Self.Description = description
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7665727473207468697320746F6F6C20746F2061204A534F4E4974656D20666F7220746865204150492E
		Function ToJSON() As JSONItem
		  /// Converts this tool to a JSONItem for the API.
		  ///
		  /// Uses the OpenAI-compatible tool format which is supported by both
		  /// Ollama and LM Studio APIs.
		  
		  Var json As New JSONItem
		  json.Value("type") = "function"
		  
		  Var functionDef As New JSONItem
		  functionDef.Value("name") = Name
		  functionDef.Value("description") = Description
		  
		  // Build parameters object
		  Var paramsObj As New JSONItem
		  paramsObj.Value("type") = "object"
		  
		  Var properties As New JSONItem
		  Var required As New JSONItem("[]")
		  
		  For Each param As LLMToolParameter In Parameters
		    Var propDef As New JSONItem
		    propDef.Value("type") = param.Type
		    propDef.Value("description") = param.Description
		    
		    If param.DefaultValue <> Nil Then
		      propDef.Value("default") = param.DefaultValue
		    End If
		    
		    properties.Value(param.Name) = propDef
		    
		    If param.Required Then
		      required.Add(param.Name)
		    End If
		  Next
		  
		  paramsObj.Value("properties") = properties
		  
		  If required.Count > 0 Then
		    paramsObj.Value("required") = required
		  End If
		  
		  functionDef.Value("parameters") = paramsObj
		  json.Value("function") = functionDef
		  
		  Return json
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7665727473207468697320746F6F6C20746F2061204A534F4E4974656D20666F722074686520436C61756465204150492E
		Function ToJSONForClaude() As JSONItem
		  /// Converts this tool to a JSONItem for the Claude API.
		  ///
		  /// Claude uses { name, description, input_schema } format.
		  
		  Var json As New JSONItem
		  json.Value("name") = Name
		  json.Value("description") = Description
		  
		  // Build input_schema object (JSON Schema format)
		  Var inputSchema As New JSONItem
		  inputSchema.Value("type") = "object"
		  
		  Var properties As New JSONItem
		  Var required As New JSONItem("[]")
		  
		  For Each param As LLMToolParameter In Parameters
		    Var propDef As New JSONItem
		    propDef.Value("type") = param.Type
		    propDef.Value("description") = param.Description
		    
		    properties.Value(param.Name) = propDef
		    
		    If param.Required Then
		      required.Add(param.Name)
		    End If
		  Next
		  
		  inputSchema.Value("properties") = properties
		  
		  If required.Count > 0 Then
		    inputSchema.Value("required") = required
		  End If
		  
		  json.Value("input_schema") = inputSchema
		  
		  Return json
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7665727473207468697320746F6F6C20746F2061204A534F4E4974656D20666F72207468652047656D696E69204150492E
		Function ToJSONForGemini() As JSONItem
		  /// Converts this tool to a JSONItem for the Gemini API.
		  ///
		  /// Gemini uses functionDeclarations format with name, description, and parameters.
		  
		  Var json As New JSONItem
		  json.Value("name") = Name
		  json.Value("description") = Description
		  
		  // Build parameters object
		  Var paramsObj As New JSONItem
		  paramsObj.Value("type") = "object"
		  
		  Var properties As New JSONItem
		  Var required As New JSONItem("[]")
		  
		  For Each param As LLMToolParameter In Parameters
		    Var propDef As New JSONItem
		    propDef.Value("type") = param.Type
		    propDef.Value("description") = param.Description
		    
		    properties.Value(param.Name) = propDef
		    
		    If param.Required Then
		      required.Add(param.Name)
		    End If
		  Next
		  
		  paramsObj.Value("properties") = properties
		  
		  If required.Count > 0 Then
		    paramsObj.Value("required") = required
		  End If
		  
		  json.Value("parameters") = paramsObj
		  
		  Return json
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7665727473207468697320746F6F6C20746F2061204A534F4E4974656D20666F7220746865204F70656E414920526573706F6E736573204150492E
		Function ToJSONForOpenAI() As JSONItem
		  /// Converts this tool to a JSONItem for the OpenAI Responses API.
		  ///
		  /// The Responses API uses a flat format: { type, name, description, parameters }
		  /// This is different from the Chat Completions format which nests under "function".
		  
		  Var json As New JSONItem
		  json.Value("type") = "function"
		  json.Value("name") = Name
		  json.Value("description") = Description
		  
		  // Build parameters object
		  Var paramsObj As New JSONItem
		  paramsObj.Value("type") = "object"
		  
		  Var properties As New JSONItem
		  Var required As New JSONItem("[]")
		  
		  For Each param As LLMToolParameter In Parameters
		    Var propDef As New JSONItem
		    propDef.Value("type") = param.Type
		    propDef.Value("description") = param.Description
		    
		    If param.DefaultValue <> Nil Then
		      propDef.Value("default") = param.DefaultValue
		    End If
		    
		    properties.Value(param.Name) = propDef
		    
		    If param.Required Then
		      required.Add(param.Name)
		    End If
		  Next
		  
		  paramsObj.Value("properties") = properties
		  
		  If required.Count > 0 Then
		    paramsObj.Value("required") = required
		  End If
		  
		  json.Value("parameters") = paramsObj
		  
		  Return json
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Represents a tool that can be called by the model.
		
		It uses the OpenAI-compatible tool format which is supported by both APIs.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 4465736372697074696F6E206F6620776861742074686520746F6F6C20646F65732E
		Description As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F662074686520746F6F6C2E
		Name As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 496E7465726E616C2073746F7261676520666F7220706172616D65746572732E
		Private Parameters() As LLMToolParameter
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
			Name="Description"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
