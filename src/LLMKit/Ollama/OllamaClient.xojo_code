#tag Class
Protected Class OllamaClient
Implements LLMClient
	#tag Method, Flags = &h0, Description = 43616E63656C7320616E79206163746976652073747265616D20636F6E6E656374696F6E73207468617420617265207573696E6720746865207370656369666965642064656C65676174652E20546869732069732063616C6C6564207768656E2074686520757365722077616E747320746F2073746F702067656E65726174696F6E2E202D2068616E646C65723A205468652064656C65676174652077686F736520636F6E6E656374696F6E732073686F756C642062652063616E63656C6C65642E
		Sub CancelForDelegate(handler As LLMStreamDelegate)
		  /// Cancels any active stream connections that are using the specified delegate.
		  /// This is called when the user wants to stop generation.
		  /// - handler: The delegate whose connections should be cancelled.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // Iterate backwards since cancel may remove items from the array.
		  For i As Integer = mConnections.LastIndex DownTo 0
		    If mConnections(i).HasDelegate(handler) Then
		      mConnections(i).Cancel
		    End If
		  Next i
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73205472756520696620697420697320706F737369626C6520746F20636F6E6E65637420746F2074686520656E64706F696E742E204F6C6C616D6120646F6573206E6F74207265717569726520616E204150492D6B65792C20736F20746869732073696D706C7920636865636B73206966207468652073657276657220697320726561636861626C652E
		Function CanConnect() As Boolean
		  /// Returns True if it is possible to connect to the endpoint.
		  /// Ollama does not require an API key, so this simply checks if the server is reachable.
		  ///
		  /// - Returns: True if the server responds successfully, False otherwise.
		  ///
		  /// Part of the LLMClient interface.
		  
		  Var url As String = BaseURL + "/api/tags"
		  Var connection As New URLConnection
		  
		  Try
		    Call connection.SendSync("GET", url, 5)
		    
		    // A 200 status means the server is reachable and responding.
		    Return connection.HTTPStatusCode = 200
		    
		  Catch e As RuntimeException
		    // Catches NetworkException, IOException, and any other network errors.
		    Return False
		    
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 496E6974696174657320616E206173796E6368726F6E6F7573206368617420726571756573742E202D20726571756573743A20546865204A534F4E4974656D20636F6E7461696E696E6720746865206368617420726571756573742E202D2068616E646C65723A2044656C656761746520746F20726563656976652073747265616D696E672063616C6C6261636B732E202D20636F6E766572736174696F6E3A2054686520636F6E766572736174696F6E20636F6E746578742E
		Sub Chat(request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Initiates an asynchronous chat request.
		  /// - request: The JSONItem containing the chat request.
		  /// - handler: Delegate to receive streaming callbacks.
		  /// - conversation: The conversation context.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // 1. Create a new, isolated connection object for this request
		  Var conn As New OllamaStreamConnection(Self, request, handler, conversation)
		  
		  // 2. Add an event handler to know when it's done
		  AddHandler conn.Complete, AddressOf HandleStreamComplete
		  
		  // 3. Add it to our array to keep it alive
		  mConnections.Add(conn)
		  
		  // 4. Tell it to start
		  conn.Send
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D206261736555524C3A204F7074696F6E616C20626173652055524C20666F72204F6C6C616D612E
		Sub Constructor(Optional baseURL As String = OllamaClient.DEFAULT_BASE_URL)
		  /// Constructor.
		  /// - baseURL: Optional base URL for Ollama.
		  
		  Self.BaseURL = baseURL
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47656E65726174657320656D62656464696E677320666F722074686520676976656E20726571756573742E2054686973206973206120626C6F636B696E672063616C6C2E20416C776179732072657475726E73206120726573706F6E7365202D20636865636B20537563636573732070726F70657274792E
		Function Embed(request As OllamaEmbeddingRequest, timeoutSeconds As Integer = 30) As OllamaEmbeddingResponse
		  /// Generates embeddings for the given request. This is a blocking call.
		  /// Always returns a response - check the Success property for errors.
		  ///
		  /// - request: The embedding request containing model and inputs.
		  /// - timeoutSeconds: Request timeout in seconds.
		  /// - Returns: The embedding response (check Success property for errors).
		  
		  If request = Nil Then
		    Return OllamaEmbeddingResponse.CreateError("Request is Nil.")
		  End If
		  
		  Var url As String = BaseURL + "/api/embed"
		  Var connection As New URLConnection
		  
		  Var requestJSON As JSONItem = request.ToJSON
		  connection.SetRequestContent(requestJSON.ToString, "application/json")
		  
		  Try
		    Var response As String = connection.SendSync("POST", url, timeoutSeconds)
		    
		    // Check for HTTP errors.
		    If connection.HTTPStatusCode <> 200 Then
		      Var errorMsg As String = "HTTP Error " + connection.HTTPStatusCode.ToString
		      // Try to parse error message from response body.
		      Try
		        Var errorJSON As New JSONItem(response)
		        If errorJSON.HasKey("error") Then
		          errorMsg = errorMsg + ": " + errorJSON.Value("error").StringValue
		        End If
		      Catch
		        // Ignore JSON parse errors for error response.
		        If response.Length > 0 Then
		          errorMsg = errorMsg + ": " + response.Left(200)
		        End If
		      End Try
		      Return OllamaEmbeddingResponse.CreateError(errorMsg)
		    End If
		    
		    // Parse the response.
		    Var responseJSON As New JSONItem(response)
		    Return OllamaEmbeddingResponse.FromJSON(responseJSON)
		    
		  Catch e As IOException
		    Return OllamaEmbeddingResponse.CreateError("Connection error: " + e.Message)
		    
		  Catch e As JSONException
		    Return OllamaEmbeddingResponse.CreateError("JSON parse error: " + e.Message)
		    
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47656E65726174657320616E20656D62656464696E6720666F7220612073696E676C6520746578742E2054686973206973206120626C6F636B696E672063616C6C2E2052657475726E7320746865207261772076616C756573206F72204E696C206F6E206572726F722E20557365204D62656453696E676C6520666F7220626574746572206572726F722068616E646C696E672E
		Function Embed(model As String, input As String, timeoutSeconds As Integer = 30) As Double()
		  /// Generates an embedding for a single text. This is a blocking call.
		  /// Returns the raw values or Nil on error. Use EmbedSingle for better error handling.
		  ///
		  /// - model: The embedding model name (e.g., "nomic-embed-text").
		  /// - input: The text to embed.
		  /// - timeoutSeconds: Request timeout in seconds.
		  /// - Returns: The embedding vector or Nil on error.
		  
		  Var request As New OllamaEmbeddingRequest(model, input)
		  Var response As OllamaEmbeddingResponse = Embed(request, timeoutSeconds)
		  
		  If response <> Nil And response.Success Then
		    Return response.FirstValues
		  End If
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47656E65726174657320656D62656464696E6773206173796E6368726F6E6F75736C792E2043616C6C7320746865206064656C656761746560207768656E20636F6D706C657465206F72206F6E206572726F722E
		Sub EmbedAsync(request As OllamaEmbeddingRequest, handler As OllamaEmbeddingDelegate)
		  /// Generates embeddings asynchronously. Calls the `delegate` when complete or on error.
		  ///
		  /// - request: The embedding request containing model and inputs.
		  /// - handler: Delegate to receive the embedding response or error.
		  
		  If request = Nil Then
		    If handler <> Nil Then
		      handler.OnEmbeddingError("Request is Nil.")
		    End If
		    Return
		  End If
		  
		  If handler = Nil Then
		    System.DebugLog("OllamaClient.EmbedAsync: Handler is Nil.")
		    Return
		  End If
		  
		  Var url As String = BaseURL + "/api/embed"
		  Var connection As New URLConnection
		  
		  Var requestJSON As JSONItem = request.ToJSON
		  connection.SetRequestContent(requestJSON.ToString, "application/json")
		  
		  // Store the handler so we can call it when done.
		  mEmbeddingHandler = handler
		  mEmbeddingConnection = connection
		  
		  // Set up event handlers for async response.
		  AddHandler connection.ContentReceived, AddressOf HandleEmbeddingContentReceived
		  AddHandler connection.Error, AddressOf HandleEmbeddingError
		  
		  // Send asynchronously.
		  connection.Send("POST", url)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47656E65726174657320656D62656464696E677320666F72206D756C7469706C6520746578747320696E206120626174636820726571756573742E2054686973206973206120626C6F636B696E672063616C6C2E
		Function EmbedBatch(model As String, inputs() As String, timeoutSeconds As Integer = 60) As OllamaEmbeddingResponse
		  /// Generates embeddings for multiple texts in a batch request. This is a blocking call.
		  ///
		  /// - model: The embedding model name (e.g., "nomic-embed-text").
		  /// - inputs: Array of texts to embed.
		  /// - timeoutSeconds: Request timeout in seconds.
		  /// - Returns: The embedding response (check Success property for errors).
		  
		  Var request As New OllamaEmbeddingRequest(model, inputs)
		  Return Embed(request, timeoutSeconds)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4368756E6B7320616E6420656D6265647320612074657874207573696E672074686520737065636966696564206368756E6B65722E2052657475726E7320656D62656464696E67732077697468206368756E6B206D65746164617461
		Function EmbedChunked(model As String, text As String, chunker As OllamaTextChunker, timeoutSecondsPerChunk As Integer = 60) As OllamaChunkedEmbeddingResult
		  /// Chunks and embeds a text using the specified chunker.
		  /// Returns embeddings with chunk metadata for later retrieval.
		  ///
		  /// - model: The embedding model name.
		  /// - text: The text to chunk and embed.
		  /// - chunker: The chunker to use for splitting text.
		  /// - timeoutSecondsPerChunk: Timeout per chunk embedding.
		  /// - Returns: Result containing all chunk embeddings and metadata.
		  
		  Var result As New OllamaChunkedEmbeddingResult
		  
		  If chunker = Nil Then
		    result.Success = False
		    result.ErrorMessage = "Chunker is Nil."
		    Return result
		  End If
		  
		  // Chunk the text.
		  Var chunks() As String = chunker.Chunk(text)
		  result.Chunks = chunks
		  
		  // Embed each chunk.
		  For i As Integer = 0 To chunks.LastIndex
		    Var chunk As String = chunks(i)
		    Var response As OllamaEmbeddingResponse = EmbedSingle(model, chunk, timeoutSecondsPerChunk)
		    
		    If Not response.Success Then
		      result.Success = False
		      result.ErrorMessage = "Failed to embed chunk " + i.ToString + ": " + response.ErrorMessage
		      result.FailedChunkIndex = i
		      Return result
		    End If
		    
		    result.Embeddings.Add(response.FirstEmbedding)
		    result.TotalTokens = result.TotalTokens + response.PromptEvalCount
		  Next i
		  
		  result.Success = True
		  Return result
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47656E65726174657320616E20656D62656464696E6720666F7220612073696E676C6520746578742E2054686973206973206120626C6F636B696E672063616C6C2E2052657475726E732066756C6C20726573706F6E736520776974682065726F722064657461696C732E
		Function EmbedSingle(model As String, input As String, timeoutSeconds As Integer = 30) As OllamaEmbeddingResponse
		  /// Generates an embedding for a single text. This is a blocking call.
		  /// Returns full response with error details - check Success property.
		  ///
		  /// - model: The embedding model name (e.g., "nomic-embed-text").
		  /// - input: The text to embed.
		  /// - timeoutSeconds: Request timeout in seconds.
		  /// - Returns: The embedding response (check Success property for errors).
		  
		  Var request As New OllamaEmbeddingRequest(model, input)
		  Return Embed(request, timeoutSeconds)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F66206D6F64656C206E616D65732074686174206172652063617061626C65206F66206368617420636F6D706C6574696F6E732028692E652E206E6F7420656D62656464696E672D6F6E6C79206D6F64656C73292E2054686973206973206120626C6F636B696E672063616C6C2E
		Function GetChatModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of model names that are capable of chat completions
		  /// (i.e. not embedding-only models). This is a blocking call.
		  ///
		  /// This method uses a hybrid approach for efficiency:
		  /// 1. First, a fast name-based heuristic filters out obvious embedding models
		  ///    (names containing "embed").
		  /// 2. For remaining models, queries the API to verify capabilities.
		  ///
		  /// - timeoutSeconds: Timeout for each API call.
		  /// - Returns: Array of model names suitable for chat.
		  
		  Var chatModels() As String
		  
		  // First get all model names.
		  Var allModelNames() As String = GetModelNames(timeoutSeconds)
		  
		  // Check each model.
		  For Each modelName As String In allModelNames
		    Var lowerName As String = modelName.Lowercase
		    
		    // Fast heuristic: Skip models with "embed" in the name.
		    // This catches common embedding models like nomic-embed-text, mxbai-embed-large,
		    // snowflake-arctic-embed, etc. without needing an API call.
		    If lowerName.Contains("embed") Then
		      Continue
		    End If
		    
		    // For models that pass the name check, verify via API.
		    // This catches edge cases where an embedding model doesn't have "embed" in its name.
		    Var model As LLMModel = GetModelDetails(modelName, timeoutSeconds)
		    
		    // If we couldn't get details, include the model (fail open).
		    // If we got details and it's not embedding-only, include it.
		    If model = Nil Or Not model.IsEmbeddingOnly Then
		      chatModels.Add(modelName)
		    End If
		  Next modelName
		  
		  Return chatModels
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 476574732064657461696C656420696E666F726D6174696F6E20666F722061207370656369666963206D6F64656C2C20696E636C7564696E672069747320636F6E74657874206C656E6774682C20706172616D65746572732C206574632E2052657475726E73204E696C20696620746865206D6F64656C206973206E6F7420666F756E64206F7220696620616E206572726F72206F63637572732E2054686973206973206120626C6F636B696E672063616C6C2E
		Function GetModelDetails(modelName As String, timeoutSeconds As Integer = 10) As LLMModel
		  /// Gets detailed information for a specific model, including its context length, parameters, etc.
		  /// Returns Nil if the model is not found or if an error occurs.
		  /// This is a blocking call.
		  ///
		  /// - modelName: The full name of the model (e.g., "qwen2:latest").
		  ///
		  /// Part of the LLMClient interface.
		  
		  // The full details of a model require two API calls. One to list all models (this endpoint
		  // returns additional details such as size on disk) and another to get all the details.
		  
		  // Determine the disk size. Annoyingly, this requires its own API call.
		  Var diskSizes() As Pair = GetModelDiskSizes
		  If diskSizes.Count = 0 Then
		    Return Nil
		  End If
		  Var diskSize As Integer = -1
		  For Each p As Pair In diskSizes
		    If p.Left = modelName Then
		      diskSize = p.Right
		      Exit
		    End If
		  Next p
		  // Note: diskSize may be -1 if not found, which is acceptable.
		  
		  Var url As String = BaseURL + "/api/show"
		  Var connection As New URLConnection
		  
		  // Create the request payload.
		  Var requestJSON As New JSONItem
		  requestJSON.Value("name") = modelName
		  
		  connection.SetRequestContent(requestJSON.ToString, "application/json")
		  
		  Var response As String = connection.SendSync("POST", url, timeoutSeconds)
		  
		  // Check for HTTP error.
		  If connection.HTTPStatusCode = 404 Then
		    
		    System.DebugLog("OllamaClient.GetModelDetails: Model not found: " + modelName)
		    Return Nil
		    
		  ElseIf connection.HTTPStatusCode <> 200 Then
		    
		    System.DebugLog("OllamaClient.GetModelDetails: HTTP Error " + connection.HTTPStatusCode.ToString)
		    Return Nil
		    
		  End If
		  
		  Return OllamaModel.FromDictionaryWithNameAndDiskSize(modelName, diskSize, ParseJSON(response))
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320616E206172726179206F66205061697273207768657265204C656674203D206D6F64656C206E616D6520616E64205269676874203D2073697A65206F6E206469736B20286279746573292E2054686973206973206120626C6F636B696E672063616C6C2E
		Private Function GetModelDiskSizes(timeoutSeconds As Integer = 5) As Pair()
		  /// Returns an array of Pairs where Left = model name and Right = size on disk (bytes).
		  /// This is a blocking call.
		  
		  Var url As String = BaseURL + "/api/tags"
		  Var connection As New URLConnection
		  
		  Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		  
		  Var result() As Pair
		  
		  // Check for HTTP error.
		  If connection.HTTPStatusCode <> 200 Then
		    System.DebugLog("OllamaClient.GetModelDiskSizes: HTTP Error " + connection.HTTPStatusCode.ToString)
		    Return result
		  End If
		  
		  Var tmp As Variant = ParseJSON(response)
		  If Not tmp IsA Dictionary Then
		    System.DebugLog("OllamClient.GetModelDiskSizes: Expected a dictionary.")
		    Return result
		  End If
		  Var responseDict As Dictionary = Dictionary(tmp)
		  
		  If Not responseDict.HasKey("models") Then
		    System.DebugLog("OllamClient.GetModelDiskSizes: Expected a `models` array.`")
		    Return result
		  End If
		  
		  Var modelsArray() As Variant = responseDict.Value("models")
		  
		  For Each modelDict As Variant In modelsArray
		    Var d As Dictionary = Dictionary(modelDict)
		    If d.HasKey("name") And d.HasKey("size") Then
		      result.Add(d.Value("name") : d.Value("size"))
		    End If
		  Next modelDict
		  
		  Return result
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F6620746865206E616D6573206F6620746865206D6F64656C73207365727665642062792074686973204F6C6C616D6120636C69656E742E2054686973206973206120626C6F636B696E672063616C6C2E20546F20676574206D6F72652064657461696C73206F6E2061206D6F64656C2C2075736520604765744D6F64656C44657461696C732829602E
		Function GetModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of the names of the models served by this Ollama client.
		  /// This is a blocking call.
		  /// To get more details on a model, use `GetModelDetails()`.
		  
		  Var models() As String
		  
		  Var url As String = BaseURL + "/api/tags"
		  Var connection As New URLConnection
		  
		  Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		  
		  // Check for HTTP error.
		  If connection.HTTPStatusCode <> 200 Then
		    System.DebugLog("OllamaClient.GetModelNames: HTTP Error " + connection.HTTPStatusCode.ToString)
		    Return models
		  End If
		  
		  Var tmp As Variant = ParseJSON(response)
		  If Not tmp IsA Dictionary Then
		    System.DebugLog("OllamaClient.GetModelNames: Expected a dictionary.")
		    Return models
		  End If
		  Var responseDict As Dictionary = Dictionary(tmp)
		  
		  If Not responseDict.HasKey("models") Then
		    System.DebugLog("OllamaClient.GetModelNames: Expected a `models` array.`")
		    Return models
		  End If
		  
		  Var modelsArray() As Variant = responseDict.Value("models")
		  For Each modelDict As Variant In modelsArray
		    If Dictionary(modelDict).HasKey("name") Then
		      models.Add(Dictionary(modelDict).Value("name"))
		    End If
		  Next modelDict
		  
		  Return models
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F6620746865206D6F64656C732063757272656E746C792072756E6E696E67206F6E2074686973204F6C6C616D61207365727665722E204C6F6773206572726F727320746F2053797374656D2E44656275674C6F672E2054686973206973206120626C6F636B696E672063616C6C2E
		Function GetRunningModels(timeoutSeconds As Integer = 5) As LLMRunningModel()
		  /// Returns an array of the models currently running on this Ollama server.
		  /// Logs errors to System.DebugLog. This is a blocking call.
		  ///
		  /// Part of the LLMClient interface.
		  
		  Var runningModels() As OllamaRunningModel
		  
		  Var url As String = BaseURL + "/api/ps"
		  Var connection As New URLConnection
		  
		  Try
		    Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		    
		    // Check for HTTP error.
		    If connection.HTTPStatusCode <> 200 Then
		      System.DebugLog("OllamaClient.GetRunningModels: HTTP Error " + connection.HTTPStatusCode.ToString)
		      Return runningModels
		    End If
		    
		    Var responseDict As Dictionary = ParseJSON(response)
		    
		    If responseDict.HasKey("models") And responseDict.Value("models").IsArray Then
		      
		      Var modelsVariantArray() As Variant = responseDict.Value("models")
		      
		      For Each v As Variant In modelsVariantArray
		        If v IsA Dictionary Then
		          Var modelDict As Dictionary = v
		          Var model As OllamaRunningModel = OllamaRunningModel.FromDictionary(modelDict)
		          If model <> Nil Then
		            runningModels.Add(model)
		          End If
		        End If
		      Next v
		      
		    End If
		    
		  Catch e As IOException
		    
		    System.DebugLog("OllamaClient.GetRunningModels: " + e.Message)
		    
		  Catch e As JSONException
		    
		    System.DebugLog("OllamaClient.GetRunningModels: Invalid JSON response.")
		    
		  End Try
		  
		  Return runningModels
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6573207468652061737796E6368726F6E6F757320656D62656464696E6720726573706F6E73652
		Private Sub HandleEmbeddingContentReceived(sender As URLConnection, url As String, httpStatus As Integer, content As String)
		  /// Handles the asynchronous embedding response.
		  
		  #Pragma Unused url
		  
		  // Remove event handlers.
		  RemoveHandler sender.ContentReceived, AddressOf HandleEmbeddingContentReceived
		  RemoveHandler sender.Error, AddressOf HandleEmbeddingError
		  
		  Var handler As OllamaEmbeddingDelegate = mEmbeddingHandler
		  mEmbeddingHandler = Nil
		  mEmbeddingConnection = Nil
		  
		  If handler = Nil Then Return
		  
		  // Check for HTTP errors.
		  If httpStatus <> 200 Then
		    handler.OnEmbeddingError("HTTP Error " + httpStatus.ToString + ": " + content)
		    Return
		  End If
		  
		  // Parse the response.
		  Try
		    Var responseJSON As New JSONItem(content)
		    Var response As OllamaEmbeddingResponse = OllamaEmbeddingResponse.FromJSON(responseJSON)
		    
		    If response <> Nil Then
		      handler.OnEmbeddingComplete(response)
		    Else
		      handler.OnEmbeddingError("Failed to parse embedding response.")
		    End If
		    
		  Catch e As JSONException
		    handler.OnEmbeddingError("JSON parse error: " + e.Message)
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6573206572726F727320647572696E67206173796E6368726F6E6F757320656D62656464696E672072657175657374732E
		Private Sub HandleEmbeddingError(sender As URLConnection, error As RuntimeException)
		  /// Handles errors during asynchronous embedding requests.
		  
		  // Remove event handlers.
		  RemoveHandler sender.ContentReceived, AddressOf HandleEmbeddingContentReceived
		  RemoveHandler sender.Error, AddressOf HandleEmbeddingError
		  
		  Var handler As OllamaEmbeddingDelegate = mEmbeddingHandler
		  mEmbeddingHandler = Nil
		  mEmbeddingConnection = Nil
		  
		  If handler <> Nil Then
		    Var errorMsg As String = "Connection error"
		    If error <> Nil Then
		      errorMsg = error.Message
		    End If
		    handler.OnEmbeddingError(errorMsg)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 43616C6C6564207768656E20616E204F6C6C616D6153747265616D436F6E6E656374696F6E2066696E697368657320697473206A6F622E202D2073656E6465723A20546865204F6C6C616D6153747265616D436F6E6E656374696F6E20746861742072616973656420746865206576656E742E202D20636F6E6E656374696F6E3A2054686520706172616D657465722066726F6D20746865206576656E742028776869636820697320616C736F207468652073656E646572292E
		Private Sub HandleStreamComplete(sender As OllamaStreamConnection, connection As OllamaStreamConnection)
		  /// Called when an OllamaStreamConnection finishes its job.
		  /// - sender: The OllamaStreamConnection that raised the event.
		  /// - connection: The parameter from the event (which is also the sender).
		  
		  // We only need one reference to the object.
		  // This is a Xojo compiler quirk with how AddHandler works.
		  #Pragma Unused connection
		  
		  // Find and remove the connection from our active array.
		  For i As Integer = mConnections.LastIndex DownTo 0
		    If mConnections(i) = sender Then
		      mConnections.RemoveAt(i)
		      Return
		    End If
		  Next
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 50617273657320612066756C6C2049534F203836303120737472696E6720696E746F2061204461746554696D65206F626A656374206F72204E696C206966206069736F537472696E676020697320696E76616C69642E204C6F677320746F2053797374656D2E44656275674C6F6720696620616E206572726F72206F63637572732E
		Shared Function ParseISO8601(isoString As String) As DateTime
		  /// Parses a full ISO 8601 string into a DateTime object or Nil if `isoString` is invalid.
		  /// Logs to System.DebugLog if an error occurs.
		  ///
		  /// This function is required because DateTime.FromString only supports SQL-style strings.
		  ///
		  /// It handles formats with UTC ('Z') or a full timezone offset
		  /// ('+HH:MM' or '-HH:MM').
		  ///
		  /// Example Inputs:
		  /// "2025-11-10T15:37:56.485629806Z"
		  /// "2025-10-17T15:15:35.143290402+01:00"
		  /// "2025-10-17T10:15:35.143290402-05:00"
		  
		  Var dateTimeString As String // The date/time part (e.g., "...T15:15:35...")
		  Var totalOffsetSeconds As Integer = 0 // Total offset from UTC in seconds
		  
		  // --- 1. Find and Parse the Timezone Offset ---
		  
		  // Check for 'Z' (UTC) first
		  If isoString.EndsWith("Z") Then
		    dateTimeString = isoString.Left(isoString.Length - 1)
		    totalOffsetSeconds = 0
		    
		  Else
		    // If not 'Z', look for a '+' or '-' offset
		    // Find the 'T' and then search for the *first* '+' or '-' *after* it.
		    Var tIndex As Integer = isoString.IndexOf("T")
		    If tIndex = -1 Then
		      System.DebugLog("OllamaModel.ParseISO8601: ISO 8601 string must contain a 'T' separator.")
		      Return Nil
		    End If
		    
		    // Find the *first* '+' or '-' after the 'T'
		    // We provide 'tIndex' as the startByteOffset
		    Var plusIndex As Integer = isoString.IndexOf(tIndex, "+")
		    Var minusIndex As Integer = isoString.IndexOf(tIndex, "-")
		    
		    // Find whichever one appeared
		    Var offsetSeparatorIndex As Integer = Max(plusIndex, minusIndex)
		    Var offsetSign As Integer = 0
		    
		    If offsetSeparatorIndex = -1 Then
		      // Neither '+' nor '-' was found after the 'T'
		      System.DebugLog("OllamaModel.ParseISO8601: String must end with Z or a valid +/-HH:MM offset.")
		      Return Nil
		    End If
		    
		    // Determine the sign
		    If offsetSeparatorIndex = plusIndex Then
		      offsetSign = 1
		    Else
		      offsetSign = -1
		    End If
		    
		    // Now we know a valid offset exists
		    // Split the string into the date/time and the offset parts.
		    dateTimeString = isoString.Left(offsetSeparatorIndex)
		    
		    // Get the offset string, e.g., "01:00"
		    Var offsetString As String = isoString.Middle(offsetSeparatorIndex + 1)
		    
		    // Parse the offset string (HH:MM)
		    Var offsetParts() As String = offsetString.Split(":")
		    If offsetParts.Count <> 2 Then
		      System.DebugLog("OllamaModel.ParseISO8601: Timezone offset must be in HH:MM format. Got: " + offsetString)
		      Return Nil
		    End If
		    
		    Try
		      // Convert offset parts to seconds
		      Var offsetHours As Integer = offsetParts(0).ToInteger
		      Var offsetMinutes As Integer = offsetParts(1).ToInteger
		      
		      // Calculate total offset in seconds, applying the sign (+ or -)
		      totalOffsetSeconds = (offsetHours * 3600 + offsetMinutes * 60) * offsetSign
		      
		    Catch err As RuntimeException
		      System.DebugLog("OllamaModel.ParseISO8601: Timezone offset contained non-numeric values.")
		      Return Nil
		    End Try
		    
		  End If
		  
		  // --- 2. Parse the Date/Time string ---
		  // At this point, dateTimeString = "2025-10-17T15:15:35.143290402"
		  
		  // Split into Date and Time parts (the 'T' was already checked for earlier)
		  Var parts() As String = dateTimeString.Split("T")
		  If parts.Count <> 2 Then
		    // This might happen with an invalid string like "YYYY-MM-DDTHH:MM+01:00" (no 'T' split)
		    System.DebugLog("OllamaModel.ParseISO8601: ISO 8601 string is malformed.")
		    Return Nil
		  End If
		  
		  // --- Parse Date Part (YYYY-MM-DD) ---
		  Var datePart As String = parts(0)
		  Var dateParts() As String = datePart.Split("-")
		  If dateParts.Count <> 3 Then
		    System.DebugLog("OllamaModel.ParseISO8601: Date part must be in YYYY-MM-DD format.")
		    Return Nil
		  End If
		  
		  // --- Parse Time Part (HH:MM:SS.NANO) ---
		  Var timePart As String = parts(1)
		  Var timeParts() As String = timePart.Split(":")
		  If timeParts.Count <> 3 Then
		    System.DebugLog("OllamaModel.ParseISO8601: Time part must be in HH:MM:SS format.")
		    Return Nil
		  End If
		  
		  // Handle fractional seconds
		  Var secondWithNanos As String = timeParts(2)
		  Var secondParts() As String = secondWithNanos.Split(".")
		  Var nanosecondString As String
		  Var nanoseconds As Integer = 0
		  
		  If secondParts.Count = 2 Then
		    // Fractional seconds exist.
		    nanosecondString = secondParts(1)
		    
		    // Normalise to 9 digits (nanoseconds).
		    If nanosecondString.Length < 9 Then
		      // Pad with zeros (e.g., .123 -> .123000000)
		      Var charsToPad As Integer = 9 - nanosecondString.Length
		      For i As Integer = 1 To charsToPad
		        nanosecondString = nanosecondString + "0"
		      Next
		    ElseIf nanosecondString.Length > 9 Then
		      // Truncate.
		      nanosecondString = nanosecondString.Left(9)
		    End If
		    
		    nanoseconds = nanosecondString.ToInteger
		    
		  ElseIf secondParts.Count <> 1 Then
		    System.DebugLog("OllamaModel.ParseISO8601: Seconds part is malformed.")
		    Return Nil
		  End If
		  
		  // --- 3. Construct the DateTime in UTC and Apply Offset ---
		  Try
		    // Convert all the string parts to integers
		    Var year As Integer = dateParts(0).ToInteger
		    Var month As Integer = dateParts(1).ToInteger
		    Var day As Integer = dateParts(2).ToInteger
		    
		    Var hour As Integer = timeParts(0).ToInteger
		    Var minute As Integer = timeParts(1).ToInteger
		    Var second As Integer = secondParts(0).ToInteger // Integer part of seconds
		    
		    // We will create the final DateTime in UTC
		    Var tz As New TimeZone("UTC")
		    
		    // 1. Create the DateTime object using the parsed time, *as if* it were in UTC.
		    //    Example: For "...T15:15:35+01:00", this creates 15:15:35 UTC.
		    Var dt As DateTime = New DateTime(year, month, day, hour, minute, second, nanoseconds, tz)
		    
		    // 2. Adjust the time to "true" UTC by *subtracting* the offset.
		    //    An offset of +01:00 (totalOffsetSeconds = 3600) means we subtract 1 hour.
		    //    An offset of -05:00 (totalOffsetSeconds = -18000) means we subtract -5 hours (i.e., add 5 hours).
		    dt = dt.AddInterval(0, 0, 0, 0, 0, -totalOffsetSeconds)
		    
		    Return dt
		    
		  Catch err As RuntimeException
		    // Raised by New DateTime if, e.g., day is 32
		    System.DebugLog("OllamaModel.ParseISO8601: OllamaModel.ParseISO8601: Parsing error.")
		    Return Nil
		  End Try
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Low-level client for communicating with the Ollama API.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 426173652055524C20666F7220746865204F6C6C616D61204150492E
		BaseURL As String = "http://localhost:11434"
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 486F6C647320616C6C206163746976652C20636F6E63757272656E742073747265616D20636F6E6E656374696F6E732E
		Private mConnections() As OllamaStreamConnection
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520636F6E6E656374696F6E20666F72207468652063757272656E74206173796E6368726F6E6F757320656D62656464696E6720726571756573742028696620616E79292E
		Private mEmbeddingConnection As URLConnection
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652064656C656761746520666F72207468652063757272656E74206173796E6368726F6E6F757320656D62656464696E67207265717565737420286966206E79292E
		Private mEmbeddingHandler As OllamaEmbeddingDelegate
	#tag EndProperty


	#tag Constant, Name = DEFAULT_BASE_URL, Type = String, Dynamic = False, Default = \"http://localhost:11434", Scope = Public, Description = 5468652064656661756C742076616C756520666F722074686520626173652055524C20666F7220616E204F6C6C616D61207365727665722E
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
			Name="BaseURL"
			Visible=false
			Group="Behavior"
			InitialValue="http://localhost:11434"
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
