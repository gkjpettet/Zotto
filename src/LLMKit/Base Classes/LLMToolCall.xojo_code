#tag Class
Protected Class LLMToolCall
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D2069643A2054686520746F6F6C2063616C6C206964656E7469666965722E202D2066756E6374696F6E4E616D653A20546865206E616D65206F66207468652066756E6374696F6E20746F2063616C6C2E202D20617267756D656E74733A20546865204A534F4E4974656D20636F6E7461696E696E672074686520617267756D656E74732E202D2070726F76696465723A20546865204C4C4D2070726F7669646572207468697320746F6F6C2063616C6C206F726967696E617465642066726F6D2E
		Sub Constructor(id As String, functionName As String, arguments As JSONItem, provider As LLMToolCall.Providers = Providers.Ollama)
		  /// Constructor.
		  /// - id: The tool call identifier.
		  /// - functionName: The name of the function to call.
		  /// - arguments: The JSONItem containing the arguments.
		  /// - provider: The LLM provider this tool call originated from.
		  
		  Self.ID = id
		  Self.FunctionName = functionName
		  Self.Arguments = arguments
		  Self.Provider = provider
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43726561746573206120746F6F6C2063616C6C2066726F6D20616E2041504920726573706F6E73652E
		Shared Function FromJSON(json As JSONItem, provider As LLMToolCall.Providers = Providers.Ollama) As LLMToolCall
		  /// Creates a tool call from an API JSON response.
		  /// - json: The JSONItem from the API.
		  /// - provider: The LLM provider this tool call originated from.
		  ///
		  /// Note: For LM Studio in streaming mode, tool calls arrive in chunks. The first chunk
		  /// typically has id, type, and function.name. Subsequent chunks only have
		  /// function.arguments fragments. This method handles partial chunks by
		  /// returning Nil for incomplete data that should be accumulated elsewhere.
		  ///
		  /// Gemini uses a different format: { name: "...", args: {...} } at the top level.
		  
		  Var id As String = ""
		  Var functionName As String = ""
		  Var arguments As JSONItem
		  
		  // Get the ID (or generate one if not present)
		  If json.HasKey("id") Then
		    id = json.Value("id")
		  Else
		    id = "call_" + Str(System.Microseconds)
		  End If
		  
		  // Auto-detect provider from JSON structure when loading from database.
		  // This handles cases where tool calls were saved with ToJSON() in provider-specific format.
		  If json.HasKey("type") Then
		    Var typeValue As String = json.Value("type").StringValue
		    If typeValue = "tool_use" Then
		      provider = Providers.Anthropic
		    ElseIf typeValue = "function_call" Then
		      provider = Providers.OpenAI
		    ElseIf typeValue = "function" And json.HasKey("function") Then
		      provider = Providers.LMStudio
		    End If
		  ElseIf json.HasKey("args") And Not json.HasKey("function") Then
		    provider = Providers.Gemini
		  End If
		  
		  // Handle Gemini's format: { name: "...", args: {...} } at top level
		  If provider = Providers.Gemini Then
		    If json.HasKey("name") Then
		      functionName = json.Value("name")
		    End If
		    
		    If json.HasKey("args") Then
		      Var argsValue As Variant = json.Value("args")
		      If argsValue <> Nil And argsValue IsA JSONItem Then
		        arguments = JSONItem(argsValue)
		      Else
		        arguments = New JSONItem
		      End If
		    Else
		      arguments = New JSONItem
		    End If
		    
		    If functionName = "" Then
		      Return Nil // Incomplete data
		    End If
		    
		    Return New LLMToolCall(id, functionName, arguments, provider)
		  End If
		  
		  // Handle Claude's format: { type: "tool_use", id: "...", name: "...", input: {...} }
		  If provider = Providers.Anthropic Then
		    If json.HasKey("id") Then
		      id = json.Value("id")
		    End If
		    
		    If json.HasKey("name") Then
		      functionName = json.Value("name")
		    End If
		    
		    If json.HasKey("input") Then
		      Var inputValue As Variant = json.Value("input")
		      If inputValue <> Nil And inputValue IsA JSONItem Then
		        arguments = JSONItem(inputValue)
		      Else
		        arguments = New JSONItem
		      End If
		    Else
		      arguments = New JSONItem
		    End If
		    
		    If functionName = "" Then
		      Return Nil // Incomplete data
		    End If
		    
		    Return New LLMToolCall(id, functionName, arguments, provider)
		  End If
		  
		  // Handle OpenAI Responses API format: { type: "function_call", call_id: "...", name: "...", arguments: "..." }
		  If provider = Providers.OpenAI Then
		    If json.HasKey("call_id") Then
		      id = json.Value("call_id")
		    ElseIf json.HasKey("id") Then
		      id = json.Value("id")
		    End If
		    
		    If json.HasKey("name") Then
		      functionName = json.Value("name")
		    End If
		    
		    If json.HasKey("arguments") Then
		      Var argsValue As Variant = json.Value("arguments")
		      If argsValue <> Nil Then
		        If argsValue IsA JSONItem Then
		          arguments = JSONItem(argsValue)
		        Else
		          // It's a string, parse it
		          Var argsString As String = argsValue.StringValue
		          If argsString <> "" Then
		            Try
		              arguments = New JSONItem(argsString)
		            Catch
		              arguments = New JSONItem
		            End Try
		          Else
		            arguments = New JSONItem
		          End If
		        End If
		      Else
		        arguments = New JSONItem
		      End If
		    Else
		      arguments = New JSONItem
		    End If
		    
		    If functionName = "" Then
		      Return Nil // Incomplete data
		    End If
		    
		    Return New LLMToolCall(id, functionName, arguments, provider)
		  End If
		  
		  // For LM Studio: Check if function data exists (may not in some streaming chunks)
		  If provider = Providers.LMStudio And Not json.HasKey("function") Then
		    // This is likely a streaming chunk without function data - return Nil
		    Return Nil
		  End If
		  
		  // Get function data
		  If Not json.HasKey("function") Then
		    // No function data - create empty arguments
		    Return New LLMToolCall(id, "", New JSONItem, provider)
		  End If
		  
		  Var functionData As JSONItem = json.Value("function")
		  
		  // Get function name if present
		  If functionData.HasKey("name") Then
		    Var nameValue As Variant = functionData.Value("name")
		    If nameValue <> Nil Then
		      functionName = nameValue.StringValue
		    End If
		  End If
		  
		  // For LM Studio: If we have no function name, this is probably an intermediate streaming chunk
		  // with just argument fragments - return Nil to signal incomplete data
		  If provider = Providers.LMStudio And functionName = "" Then
		    Return Nil
		  End If
		  
		  // Get arguments - it might be a JSON object or a string
		  Try
		    If functionData.HasKey("arguments") Then
		      Var argsValue As Variant = functionData.Value("arguments")
		      
		      If argsValue <> Nil Then
		        // Check if it's already a JSONItem (object)
		        If argsValue IsA JSONItem Then
		          arguments = JSONItem(argsValue)
		        Else
		          // It's a string, parse it (but only if non-empty)
		          Var argsString As String = argsValue.StringValue
		          If argsString <> "" Then
		            arguments = New JSONItem(argsString)
		          Else
		            arguments = New JSONItem
		          End If
		        End If
		      Else
		        arguments = New JSONItem
		      End If
		    Else
		      arguments = New JSONItem
		    End If
		  Catch e As JSONException
		    // If parsing fails, create empty object
		    arguments = New JSONItem
		  End Try
		  
		  Return New LLMToolCall(id, functionName, arguments, provider)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47657473206120626F6F6C65616E20617267756D656E7427732076616C7565206279206E616D652E202D206E616D653A2054686520706172616D65746572206E616D652E202D2064656661756C7456616C75653A205468652076616C756520746F2072657475726E206966206E6F7420666F756E642E
		Function GetBooleanArgument(name As String, Optional defaultValue As Boolean = False) As Boolean
		  /// Gets a boolean argument's value by name.
		  /// - name: The parameter name.
		  /// - defaultValue: The value to return if not found.
		  
		  Try
		    If Arguments.HasKey(name) Then
		      Return Arguments.Value(name)
		    End If
		  Catch
		  End Try
		  
		  Return defaultValue
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 476574732061206E756D6572696320617267756D656E7427732076616C7565206279206E616D652E202D206E616D653A2054686520706172616D65746572206E616D652E202D2064656661756C7456616C75653A205468652076616C756520746F2072657475726E206966206E6F7420666F756E642E
		Function GetNumberArgument(name As String, Optional defaultValue As Double = 0.0) As Double
		  /// Gets a numeric argument's value by name.
		  /// - name: The parameter name.
		  /// - defaultValue: The value to return if not found.
		  
		  Try
		    If Arguments.HasKey(name) Then
		      Return Arguments.Value(name)
		    End If
		  Catch
		  End Try
		  
		  Return defaultValue
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47657473206120737472696E6720617267756D656E7427732076616C7565206279206E616D652E202D206E616D653A2054686520706172616D65746572206E616D652E202D2064656661756C7456616C75653A205468652076616C756520746F2072657475726E206966206E6F7420666F756E642E
		Function GetStringArgument(name As String, Optional defaultValue As String = "") As String
		  /// Gets a string argument's value by name.
		  /// - name: The parameter name.
		  /// - defaultValue: The value to return if not found.
		  
		  Try
		    If Arguments.HasKey(name) Then
		      Return Arguments.Value(name)
		    End If
		  Catch
		  End Try
		  
		  Return defaultValue
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E766572747320746F204A534F4E20666F722073656E64696E67206261636B20746F20746865204150492E
		Function ToJSON() As JSONItem
		  /// Converts to JSON for sending back to the API.
		  ///
		  /// The format differs slightly between providers:
		  /// - Ollama: Arguments as JSONItem object in function.arguments
		  /// - LM Studio: Arguments as JSON string, includes "type": "function"
		  /// - Gemini: Uses functionCall with name and args at top level
		  /// - Claude: Uses tool_use with id, name, and input at top level
		  
		  Var json As New JSONItem
		  
		  // Handle Gemini's format: { name: "...", args: {...} }
		  If Self.Provider = Providers.Gemini Then
		    json.Value("name") = FunctionName
		    json.Value("args") = Arguments
		    Return json
		  End If
		  
		  // Handle Claude's format: { type: "tool_use", id: "...", name: "...", input: {...} }
		  If Self.Provider = Providers.Anthropic Then
		    json.Value("type") = "tool_use"
		    json.Value("id") = ID
		    json.Value("name") = FunctionName
		    json.Value("input") = Arguments
		    Return json
		  End If
		  
		  // Handle OpenAI Responses API format: { type: "function_call", call_id: "...", name: "...", arguments: "..." }
		  If Self.Provider = Providers.OpenAI Then
		    json.Value("type") = "function_call"
		    json.Value("call_id") = ID
		    json.Value("name") = FunctionName
		    json.Value("arguments") = Arguments.ToString
		    Return json
		  End If
		  
		  json.Value("id") = ID
		  
		  // LM Studio includes "type": "function" at root level
		  If Self.Provider = Providers.LMStudio Then
		    json.Value("type") = "function"
		  End If
		  
		  Var functionData As New JSONItem
		  functionData.Value("name") = FunctionName
		  
		  // Format arguments based on provider
		  If Self.Provider = Providers.LMStudio Then
		    // LM Studio expects arguments as a JSON string
		    functionData.Value("arguments") = Arguments.ToString
		  Else
		    // Ollama expects arguments as a JSON object
		    functionData.Value("arguments") = Arguments
		  End If
		  
		  json.Value("function") = functionData
		  
		  Return json
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Represents a tool call made by the model.
		
		The provider parameter controls serialisation behaviour for API compatibility.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 417267756D656E74732061732061204A534F4E4974656D20287061727365642066726F6D20746865206D6F64656C277320726573706F6E7365292E
		Arguments As JSONItem
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4E616D65206F662074686520746F6F6C206265696E672063616C6C65642E
		FunctionName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 556E69717565206964656E74696669657220666F72207468697320746F6F6C2063616C6C2E
		ID As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865204C4C4D2070726F7669646572207468697320746F6F6C2063616C6C206F726967696E617465642066726F6D2E
		Provider As LLMToolCall.Providers
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 47656D696E69277320746166757369676E61747572652C207265717569726564206F6F72206D756C74692D7475726E2066756E6374696F6E2063616C6C696E672077697468207468696E6B696E67206D6F64656C732E
		ThoughtSignature As String
	#tag EndProperty


	#tag Enum, Name = Providers, Type = Integer, Flags = &h0, Description = 546865204C4C4D2070726F76696465727320737570706F727465642062792074686520546F6F6C43616C6C20636C6173732E
		Ollama
		  LMStudio
		  Gemini
		  Anthropic
		OpenAI
	#tag EndEnum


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
			Name="ThoughtSignature"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="FunctionName"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
