#tag Module
Protected Module BuiltInTools
	#tag Method, Flags = &h21, Description = 436F756E747320746865206E756D626572206F66206974656D7320696E206120666F6C6465722E
		Private Function CountFolderItems(folder As XKFolder) As Integer
		  /// Counts the number of items in a folder (recursively).
		  
		  Var count As Integer = folder.Children.Count
		  For Each child As XKNode In folder.Children
		    If child IsA XKFolder Then
		      count = count + CountFolderItems(XKFolder(child))
		    End If
		  Next child
		  Return count
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 457865637574657320746865204765745369676E617475726507320746EFBFBDEFBFBDEFBFBD46EFBFBD0765742006EFBFBD46EFBFBDEFBFBD42EFBFBD0726EFBFBD06572747EFBFBD0736EFBFBD76EFBFBD47572657032E
		Private Function ExecuteGetSignatures(arguments As JSONItem) As MCPToolResult
		  /// Executes the GetSignatures tool to get method/property signatures.
		  ///
		  /// Returns signatures (not code) for methods and properties in a class/module.
		  /// Use this to understand the API of a class before reading specific code.
		  ///
		  /// Parameters (from arguments):
		  /// - projectPath (String, optional): Path to .xojo_project file.
		  /// - nodeId (String, required): The class/module node ID to get signatures from.
		  /// - includePrivate (Boolean, optional): Include private members. Default: false.
		  ///
		  /// Returns an MCPToolResult containing the signatures.
		  
		  Var result As New MCPToolResult
		  
		  Try
		    // Get the project path.
		    Var projectPath As String = GetProjectPath(arguments)
		    If projectPath = "" Then
		      result.IsError = True
		      result.AddText("Error: No project path specified or no IDE-connected project available.")
		      Return result
		    End If
		    
		    // Get nodeId (required).
		    Var nodeId As String = ""
		    If arguments <> Nil And arguments.HasKey("nodeId") Then
		      nodeId = arguments.Value("nodeId").StringValue
		    End If
		    If nodeId = "" Then
		      result.IsError = True
		      result.AddText("Error: nodeId parameter is required.")
		      Return result
		    End If
		    
		    // Get includePrivate option.
		    Var includePrivate As Boolean = False
		    If arguments <> Nil And arguments.HasKey("includePrivate") Then
		      includePrivate = arguments.Value("includePrivate").BooleanValue
		    End If
		    
		    // Get or parse the project.
		    Var project As XKProject = GetOrParseProject(projectPath)
		    If project = Nil Then
		      result.IsError = True
		      result.AddText("Error: Failed to parse project.")
		      Return result
		    End If
		    
		    // Find the node.
		    Var node As XKNode = project.FindNode(nodeId)
		    If node = Nil Then
		      result.IsError = True
		      result.AddText("Error: Node not found: '" + nodeId + "'.")
		      Return result
		    End If
		    
		    // Build signatures output.
		    Var output As New JSONItem
		    output.Value("nodeId") = nodeId
		    output.Value("nodeName") = node.DisplayName
		    output.Value("nodeType") = node.NodeTypeName
		    
		    // Add superclass/interfaces for classes.
		    If node IsA XKClass Then
		      Var cls As XKClass = XKClass(node)
		      If cls.SuperClassName <> "" Then output.Value("super") = cls.SuperClassName
		      If cls.Interfaces.Count > 0 Then
		        Var ifaces As New JSONItem
		        For Each iface As String In cls.Interfaces
		          ifaces.Add(iface)
		        Next iface
		        output.Value("interfaces") = ifaces
		      End If
		    End If
		    
		    // Collect methods.
		    Var methodsArr() As JSONItem
		    
		    // Collect properties.
		    Var propertiesArr() As JSONItem
		    
		    // Collect constants.
		    Var constantsArr() As JSONItem
		    
		    // Collect events.
		    Var eventsArr() As JSONItem
		    
		    For Each child As XKNode In node.Children
		      If child IsA XKMethod Then
		        Var m As XKMethod = XKMethod(child)
		        // Skip private if not requested.
		        If Not includePrivate And m.AccessModifierName = "Private" Then Continue
		        
		        Var sig As New JSONItem
		        sig.Value("id") = m.NodeId
		        sig.Value("n") = m.Name
		        sig.Value("a") = m.AccessModifierName
		        If m.ReturnType <> "" Then sig.Value("ret") = m.ReturnType
		        
		        // Build parameter string.
		        If m.Parameters.Count > 0 Then
		          Var params() As String
		          For Each p As XKParameter In m.Parameters
		            params.Add(p.Name + " As " + p.DataType)
		          Next p
		          sig.Value("params") = String.FromArray(params, ", ")
		        End If
		        
		        methodsArr.Add(sig)
		        
		      ElseIf child IsA XKProperty Then
		        Var p As XKProperty = XKProperty(child)
		        If Not includePrivate And p.AccessModifierName = "Private" Then Continue
		        
		        Var prop As New JSONItem
		        prop.Value("n") = p.Name
		        prop.Value("dt") = p.DataType
		        prop.Value("a") = p.AccessModifierName
		        propertiesArr.Add(prop)
		        
		      ElseIf child IsA XKConstant Then
		        Var c As XKConstant = XKConstant(child)
		        If Not includePrivate And c.Scope = "Private" Then Continue
		        
		        Var con As New JSONItem
		        con.Value("n") = c.Name
		        con.Value("dt") = c.DataType
		        con.Value("v") = c.DefaultValue
		        constantsArr.Add(con)
		        
		      ElseIf child IsA XKEvent Then
		        Var ev As XKEvent = XKEvent(child)
		        
		        Var evItem As New JSONItem
		        evItem.Value("id") = ev.NodeId
		        evItem.Value("n") = ev.Name
		        eventsArr.Add(evItem)
		      End If
		    Next child
		    
		    // Build JSON arrays from the collected items.
		    If methodsArr.Count > 0 Then
		      Var methodsJson As New JSONItem
		      For Each item As JSONItem In methodsArr
		        methodsJson.Add(item)
		      Next item
		      output.Value("methods") = methodsJson
		    End If
		    
		    If propertiesArr.Count > 0 Then
		      Var propsJson As New JSONItem
		      For Each item As JSONItem In propertiesArr
		        propsJson.Add(item)
		      Next item
		      output.Value("properties") = propsJson
		    End If
		    
		    If constantsArr.Count > 0 Then
		      Var constsJson As New JSONItem
		      For Each item As JSONItem In constantsArr
		        constsJson.Add(item)
		      Next item
		      output.Value("constants") = constsJson
		    End If
		    
		    If eventsArr.Count > 0 Then
		      Var eventsJson As New JSONItem
		      For Each item As JSONItem In eventsArr
		        eventsJson.Add(item)
		      Next item
		      output.Value("events") = eventsJson
		    End If
		    
		    // Build header.
		    Var header As String = "Signatures for: " + node.DisplayName + " (" + node.NodeTypeName + ")" + Chr(10)
		    header = header + "Methods: " + Str(methodsArr.Count) + ", Properties: " + Str(propertiesArr.Count)
		    header = header + ", Constants: " + Str(constantsArr.Count) + ", Events: " + Str(eventsArr.Count) + Chr(10)
		    header = header + "Use ReadCode with a method's nodeId to see implementation." + Chr(10) + Chr(10)
		    
		    result.AddText(header + output.ToString)
		    Return result
		    
		  Catch e As RuntimeException
		    result.IsError = True
		    result.AddText("Error: " + e.Message)
		    Return result
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 457865637574657320746865204C6973744974656D7320746F6F6C20746F206C697374206306EFBFBD096C6472656E206F662061206E6F64652E
		Private Function ExecuteListItems(arguments As JSONItem) As MCPToolResult
		  /// Executes the ListItems tool to list children of a node.
		  ///
		  /// Returns immediate children of a specified node with basic info.
		  /// Use this to drill down into folders, classes, modules, etc.
		  ///
		  /// Parameters (from arguments):
		  /// - projectPath (String, optional): Path to .xojo_project file.
		  /// - nodeId (String, required): The node ID to list children of.
		  ///
		  /// Returns an MCPToolResult containing the children list.
		  
		  Var result As New MCPToolResult
		  
		  Try
		    // Get the project path.
		    Var projectPath As String = GetProjectPath(arguments)
		    If projectPath = "" Then
		      result.IsError = True
		      result.AddText("Error: No project path specified or no IDE-connected project available.")
		      Return result
		    End If
		    
		    // Get nodeId (required).
		    Var nodeId As String = ""
		    If arguments <> Nil And arguments.HasKey("nodeId") Then
		      nodeId = arguments.Value("nodeId").StringValue
		    End If
		    If nodeId = "" Then
		      result.IsError = True
		      result.AddText("Error: nodeId parameter is required. Use ProjectOverview to find node IDs.")
		      Return result
		    End If
		    
		    // Get or parse the project.
		    Var project As XKProject = GetOrParseProject(projectPath)
		    If project = Nil Then
		      result.IsError = True
		      result.AddText("Error: Failed to parse project.")
		      Return result
		    End If
		    
		    // Find the node.
		    Var node As XKNode = project.FindNode(nodeId)
		    If node = Nil Then
		      result.IsError = True
		      result.AddText("Error: Node not found: '" + nodeId + "'. Check the nodeId is correct.")
		      Return result
		    End If
		    
		    // Build children list.
		    Var output As New JSONItem
		    output.Value("nodeId") = nodeId
		    output.Value("nodeName") = node.DisplayName
		    output.Value("nodeType") = node.NodeTypeName
		    
		    Var childrenArray() As JSONItem
		    
		    For Each child As XKNode In node.Children
		      Var item As New JSONItem
		      item.Value("id") = child.NodeId
		      item.Value("n") = child.DisplayName
		      item.Value("t") = child.NodeTypeName
		      
		      // Add type-specific info.
		      If child IsA XKMethod Then
		        Var m As XKMethod = XKMethod(child)
		        item.Value("ret") = m.ReturnType
		        item.Value("params") = m.Parameters.Count
		      ElseIf child IsA XKProperty Then
		        Var p As XKProperty = XKProperty(child)
		        item.Value("dt") = p.DataType
		      ElseIf child IsA XKConstant Then
		        Var c As XKConstant = XKConstant(child)
		        item.Value("dt") = c.DataType
		      ElseIf child IsA XKFolder Then
		        item.Value("items") = CountFolderItems(XKFolder(child))
		      ElseIf child IsA XKClass Then
		        item.Value("members") = child.Children.Count
		      ElseIf child IsA XKModule Then
		        item.Value("members") = child.Children.Count
		      End If
		      
		      childrenArray.Add(item)
		    Next child
		    
		    // Build children JSON array.
		    Var childrenJson As New JSONItem
		    For Each jsonItem As JSONItem In childrenArray
		      childrenJson.Add(jsonItem)
		    Next jsonItem
		    
		    output.Value("children") = childrenJson
		    output.Value("count") = node.Children.Count
		    
		    // Build header.
		    Var header As String = "Node: " + node.DisplayName + " (" + node.NodeTypeName + ")" + Chr(10)
		    header = header + "Children: " + Str(node.Children.Count) + Chr(10) + Chr(10)
		    
		    result.AddText(header + output.ToString)
		    Return result
		    
		  Catch e As RuntimeException
		    result.IsError = True
		    result.AddText("Error: " + e.Message)
		    Return result
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 45786563757465732074686520507206EFBFBDEFBFBD563744EFBFBD66572766EFBFBD570720746F6F6C20666F7220612071070569636B20636F64656261736520730756EFBFBD1727EFBFBD
		Private Function ExecuteProjectOverview(arguments As JSONItem) As MCPToolResult
		  /// Executes the ProjectOverview tool for a quick codebase summary.
		  ///
		  /// Returns a lightweight overview of the project structure showing only
		  /// top-level folders and item counts. Designed for minimal token usage.
		  ///
		  /// Parameters (from arguments):
		  /// - projectPath (String, optional): Path to .xojo_project file. Uses IDE-connected project if omitted.
		  ///
		  /// Returns an MCPToolResult containing the project overview.
		  
		  Var result As New MCPToolResult
		  
		  Try
		    // Get the project path.
		    Var projectPath As String = GetProjectPath(arguments)
		    If projectPath = "" Then
		      result.IsError = True
		      result.AddText("Error: No project path specified or no IDE-connected project available.")
		      Return result
		    End If
		    
		    // Get or parse the project.
		    Var project As XKProject = GetOrParseProject(projectPath)
		    If project = Nil Then
		      result.IsError = True
		      result.AddText("Error: Failed to parse project at '" + projectPath + "'.")
		      Return result
		    End If
		    
		    // Build a compact overview.
		    Var output As New JSONItem
		    output.Value("name") = project.Name
		    output.Value("type") = project.ProjectType
		    
		    // Count top-level items by type.
		    Var counts As New Dictionary
		    Var topLevelItems() As JSONItem
		    
		    For Each child As XKNode In project.Children
		      // Track type counts.
		      Var typeName As String = child.NodeTypeName
		      If counts.HasKey(typeName) Then
		        counts.Value(typeName) = counts.Value(typeName).IntegerValue + 1
		      Else
		        counts.Value(typeName) = 1
		      End If
		      
		      // Add item to list with nested counts for folders.
		      Var item As New JSONItem
		      item.Value("id") = child.NodeId
		      item.Value("n") = child.DisplayName
		      item.Value("t") = typeName
		      
		      // For folders, add content counts.
		      If child IsA XKFolder Then
		        Var folder As XKFolder = XKFolder(child)
		        item.Value("items") = CountFolderItems(folder)
		      ElseIf child IsA XKClass Then
		        Var cls As XKClass = XKClass(child)
		        item.Value("members") = cls.Children.Count
		      ElseIf child IsA XKModule Then
		        Var xkMod As XKModule = XKModule(child)
		        item.Value("members") = xkMod.Children.Count
		      End If
		      
		      topLevelItems.Add(item)
		    Next child
		    
		    // Add counts summary.
		    Var countsJson As New JSONItem
		    For Each key As Variant In counts.Keys
		      countsJson.Value(key.StringValue) = counts.Value(key)
		    Next key
		    output.Value("counts") = countsJson
		    
		    // Build items array.
		    Var itemsArray As New JSONItem
		    For Each jsonItem As JSONItem In topLevelItems
		      itemsArray.Add(jsonItem)
		    Next jsonItem
		    output.Value("items") = itemsArray
		    
		    // Build header.
		    Var header As String = "Project: " + project.Name + " (" + project.ProjectType + ")" + Chr(10)
		    header = header + "Use ListItems with a nodeId to explore folders. Use GetSignatures to see method/property details." + Chr(10) + Chr(10)
		    
		    result.AddText(header + output.ToString)
		    Return result
		    
		  Catch e As RuntimeException
		    result.IsError = True
		    result.AddText("Error: " + e.Message)
		    Return result
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 45786563757465732074686520526506164436EFBFBD46520746EFBFBDEFBFBDEFBFBD46EFBFBD2656164206EFBFBD46EFBFBDEFBFBD420636EFBFBD4652
		Private Function ExecuteReadCode(arguments As JSONItem) As MCPToolResult
		  /// Executes the ReadCode tool to read method code.
		  ///
		  /// Returns the actual code implementation of a specific method or event.
		  /// Use GetSignatures first to find the method nodeId.
		  ///
		  /// Parameters (from arguments):
		  /// - projectPath (String, optional): Path to .xojo_project file.
		  /// - nodeId (String, required): The method/event node ID to read code from.
		  ///
		  /// Returns an MCPToolResult containing the code.
		  
		  Var result As New MCPToolResult
		  
		  Try
		    // Get the project path.
		    Var projectPath As String = GetProjectPath(arguments)
		    If projectPath = "" Then
		      result.IsError = True
		      result.AddText("Error: No project path specified or no IDE-connected project available.")
		      Return result
		    End If
		    
		    // Get nodeId (required).
		    Var nodeId As String = ""
		    If arguments <> Nil And arguments.HasKey("nodeId") Then
		      nodeId = arguments.Value("nodeId").StringValue
		    End If
		    If nodeId = "" Then
		      result.IsError = True
		      result.AddText("Error: nodeId parameter is required. Use GetSignatures to find method nodeIds.")
		      Return result
		    End If
		    
		    // Get or parse the project.
		    Var project As XKProject = GetOrParseProject(projectPath)
		    If project = Nil Then
		      result.IsError = True
		      result.AddText("Error: Failed to parse project.")
		      Return result
		    End If
		    
		    // Find the node.
		    Var node As XKNode = project.FindNode(nodeId)
		    If node = Nil Then
		      result.IsError = True
		      result.AddText("Error: Node not found: '" + nodeId + "'.")
		      Return result
		    End If
		    
		    // Get the code based on node type.
		    Var code As String = ""
		    Var signature As String = ""
		    
		    If node IsA XKMethod Then
		      Var m As XKMethod = XKMethod(node)
		      code = String.FromArray(m.CodeLines, Chr(10))
		      
		      // Build signature.
		      signature = m.AccessModifierName + " "
		      If m.IsShared Then signature = signature + "Shared "
		      If m.ReturnType = "" Then
		        signature = signature + "Sub " + m.Name
		      Else
		        signature = signature + "Function " + m.Name
		      End If
		      
		      // Add parameters.
		      If m.Parameters.Count > 0 Then
		        Var params() As String
		        For Each p As XKParameter In m.Parameters
		          Var paramStr As String = p.Name + " As " + p.DataType
		          If p.DefaultValue <> "" Then paramStr = paramStr + " = " + p.DefaultValue
		          params.Add(paramStr)
		        Next p
		        signature = signature + "(" + String.FromArray(params, ", ") + ")"
		      Else
		        signature = signature + "()"
		      End If
		      
		      If m.ReturnType <> "" Then
		        signature = signature + " As " + m.ReturnType
		      End If
		      
		    ElseIf node IsA XKEvent Then
		      Var ev As XKEvent = XKEvent(node)
		      code = String.FromArray(ev.CodeLines, Chr(10))
		      signature = "Event " + ev.Name
		      
		    Else
		      result.IsError = True
		      result.AddText("Error: Node is not a method or event. Got: " + node.NodeTypeName)
		      Return result
		    End If
		    
		    // Build structured JSON output.
		    Var output As New JSONItem
		    output.Value("nodeId") = nodeId
		    output.Value("signature") = signature
		    output.Value("lineCount") = code.Split(Chr(10)).Count
		    output.Value("code") = code

		    result.AddText(output.ToString)
		    Return result
		    
		  Catch e As RuntimeException
		    result.IsError = True
		    result.AddText("Error: " + e.Message)
		    Return result
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 45786563757465732074686520536561726306EFBFBD36EFBFBD46520746EFBFBDEFBFBDEFBFBD46EFBFBD36561726036820666F7220636F64652070617474065726EFBFBD
		Private Function ExecuteSearchCode(arguments As JSONItem) As MCPToolResult
		  /// Executes the SearchCode tool to search for code patterns.
		  ///
		  /// Searches the entire project for a text pattern and returns matching
		  /// locations. Similar to grep but for Xojo projects.
		  ///
		  /// Parameters (from arguments):
		  /// - projectPath (String, optional): Path to .xojo_project file.
		  /// - pattern (String, required): The text pattern to search for (case-insensitive).
		  /// - maxResults (Integer, optional): Maximum results to return. Default: 20.
		  ///
		  /// Returns an MCPToolResult containing matching locations.
		  
		  Var result As New MCPToolResult
		  
		  Try
		    // Get the project path.
		    Var projectPath As String = GetProjectPath(arguments)
		    If projectPath = "" Then
		      result.IsError = True
		      result.AddText("Error: No project path specified or no IDE-connected project available.")
		      Return result
		    End If
		    
		    // Get pattern (required).
		    Var pattern As String = ""
		    If arguments <> Nil And arguments.HasKey("pattern") Then
		      pattern = arguments.Value("pattern").StringValue
		    End If
		    If pattern = "" Then
		      result.IsError = True
		      result.AddText("Error: pattern parameter is required.")
		      Return result
		    End If
		    
		    // Get maxResults option.
		    Var maxResults As Integer = 20
		    If arguments <> Nil And arguments.HasKey("maxResults") Then
		      maxResults = arguments.Value("maxResults").IntegerValue
		      If maxResults < 1 Then maxResults = 20
		      If maxResults > 100 Then maxResults = 100
		    End If
		    
		    // Get or parse the project.
		    Var project As XKProject = GetOrParseProject(projectPath)
		    If project = Nil Then
		      result.IsError = True
		      result.AddText("Error: Failed to parse project.")
		      Return result
		    End If
		    
		    // Search the project.
		    Var matchesArr() As JSONItem
		    Var matchCount As Integer = 0
		    Var truncated As Boolean = False
		    
		    // Recursively search all nodes.
		    SearchNodeForPattern(project, pattern.Lowercase, matchesArr, matchCount, maxResults, truncated)
		    
		    // Build matches JSON array.
		    Var matchesJson As New JSONItem
		    For Each item As JSONItem In matchesArr
		      matchesJson.Add(item)
		    Next item
		    
		    // Build output.
		    Var output As New JSONItem
		    output.Value("pattern") = pattern
		    output.Value("matchCount") = matchCount
		    output.Value("truncated") = truncated
		    output.Value("matches") = matchesJson
		    
		    // Build header.
		    Var header As String = "Search: """ + pattern + """" + Chr(10)
		    header = header + "Found: " + Str(matchCount) + " matches"
		    If truncated Then
		      header = header + " (showing first " + Str(maxResults) + ")"
		    End If
		    header = header + Chr(10) + "Use ReadCode with a nodeId to see full implementation." + Chr(10) + Chr(10)
		    
		    result.AddText(header + output.ToString)
		    Return result
		    
		  Catch e As RuntimeException
		    result.IsError = True
		    result.AddText("Error: " + e.Message)
		    Return result
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 457865637574657320612062756C69742D696E20746F6F6C20616E642072657475726E7320746865207265756C742E
		Protected Function ExecuteTool(toolName As String, arguments As JSONItem) As MCPToolResult
		  /// Executes a built-in tool and returns the result.
		  ///
		  /// This is the central dispatcher for all built-in tools. It routes tool calls
		  /// to the appropriate handler based on the tool name.
		  ///
		  /// - toolName: The name of the tool to execute.
		  /// - arguments: The tool arguments as a JSONItem.
		  /// Returns an MCPToolResult containing the tool output.
		  
		  Select Case toolName
		  Case "ProjectOverview"
		    Return ExecuteProjectOverview(arguments)
		    
		  Case "ListItems"
		    Return ExecuteListItems(arguments)
		    
		  Case "GetSignatures"
		    Return ExecuteGetSignatures(arguments)
		    
		  Case "ReadCode"
		    Return ExecuteReadCode(arguments)
		    
		  Case "SearchCode"
		    Return ExecuteSearchCode(arguments)

		  Case "SearchDocs"
		    Return ExecuteSearchDocs(arguments)

		  Else
		    // Unknown built-in tool.
		    Var result As New MCPToolResult
		    result.IsError = True
		    result.AddText("Error: Unknown built-in tool '" + toolName + "'")
		    Return result
		  End Select
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 47657473206F72207061727365732074686520707206F6A6563742061742074686520676976656E20706174682
		Private Function GetOrParseProject(projectPath As String) As XKProject
		  /// Gets or parses the project at the given path.
		  ///
		  /// If the App already has a ParsedProject with the same path, it returns that.
		  /// Otherwise, it parses the project fresh using the appropriate parser based
		  /// on file format (.xojo_project or .xojo_xml_project).
		  ///
		  /// - projectPath: The path to the project file.
		  /// Returns the XKProject or Nil if parsing fails.

		  // Check if App already has this project parsed.
		  If App.ParsedProject <> Nil Then
		    If App.ParsedProject.ProjectFilePath = projectPath Then
		      Return App.ParsedProject
		    End If
		  End If

		  // Parse the project fresh using the appropriate parser.
		  Var lastError As String
		  Var detectedFormat As Double
		  Var project As XKProject = ProjectParserHelper.ParseProject(projectPath, lastError, detectedFormat)

		  If project = Nil Then
		    LogKit.Error("BuiltInTools.GetOrParseProject: Failed to parse - " + lastError)
		  End If

		  Return project
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 47657473207468652070726F6A65637420706174682066726F6D20617267756D656E7473206F722074686520494445206F6E6E656374656420707206F6A6563742
		Private Function GetProjectPath(arguments As JSONItem) As String
		  /// Gets the project path from arguments or the IDE-connected project.
		  ///
		  /// Priority:
		  /// 1. Explicit projectPath in arguments
		  /// 2. App.IDEClient.SelectedProject.ShellPath (if IDE is connected)
		  ///
		  /// Returns the project path or empty string if not available.
		  
		  // Check for explicit projectPath argument.
		  If arguments <> Nil And arguments.HasKey("projectPath") Then
		    Var path As String = arguments.Value("projectPath").StringValue
		    If path <> "" Then Return path
		  End If
		  
		  // Try to get from IDE client.
		  If App.IDEClient <> Nil And App.IDEClient.IsConnected Then
		    Var selectedProject As IDEProject = App.IDEClient.SelectedProject
		    If selectedProject <> Nil And selectedProject.ShellPath <> "" Then
		      Return selectedProject.ShellPath
		    End If
		  End If
		  
		  Return ""
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656375727369766506C79207365617260368657320612006E6F646520666F7220612070617470465726E2E
		Private Sub SearchNodeForPattern(node As XKNode, pattern As String, matches() As JSONItem, ByRef matchCount As Integer, maxResults As Integer, ByRef truncated As Boolean)
		  /// Recursively searches a node for a pattern.
		  ///
		  /// - node: The node to search.
		  /// - pattern: The lowercase pattern to search for.
		  /// - matches: Array of JSONItem to add matches to.
		  /// - matchCount: Running count of matches (ByRef).
		  /// - maxResults: Maximum matches to include in output.
		  /// - truncated: Set to true if results were truncated (ByRef).
		  
		  If truncated Then Return // Already hit limit.
		  
		  // Check if this node has searchable code.
		  Var code As String = ""
		  Var nodeType As String = node.NodeTypeName
		  
		  If node IsA XKMethod Then
		    code = String.FromArray(XKMethod(node).CodeLines, Chr(10))
		  ElseIf node IsA XKEvent Then
		    code = String.FromArray(XKEvent(node).CodeLines, Chr(10))
		  End If
		  
		  // Search code if present.
		  If code <> "" Then
		    Var lowerCode As String = code.Lowercase
		    If lowerCode.IndexOf(pattern) >= 0 Then
		      matchCount = matchCount + 1
		      
		      If matches.Count < maxResults Then
		        Var match As New JSONItem
		        match.Value("id") = node.NodeId
		        match.Value("n") = node.DisplayName
		        match.Value("t") = nodeType
		        
		        // Get parent info.
		        If node.Parent <> Nil Then
		          match.Value("parent") = node.Parent.DisplayName
		        End If
		        
		        // Find the line containing the match.
		        Var lines() As String = code.Split(Chr(10))
		        For lineNum As Integer = 0 To lines.Count - 1
		          If lines(lineNum).Lowercase.IndexOf(pattern) >= 0 Then
		            match.Value("line") = lineNum + 1
		            // Include a snippet (truncated if long).
		            Var snippet As String = lines(lineNum).Trim
		            If snippet.Length > 80 Then snippet = snippet.Left(80) + "..."
		            match.Value("snippet") = snippet
		            Exit
		          End If
		        Next lineNum
		        
		        matches.Add(match)
		      Else
		        truncated = True
		      End If
		    End If
		  End If
		  
		  // Also check node name.
		  If node.DisplayName.Lowercase.IndexOf(pattern) >= 0 Then
		    matchCount = matchCount + 1
		    
		    If matches.Count < maxResults And Not truncated Then
		      Var match As New JSONItem
		      match.Value("id") = node.NodeId
		      match.Value("n") = node.DisplayName
		      match.Value("t") = nodeType
		      match.Value("matchType") = "name"
		      
		      If node.Parent <> Nil Then
		        match.Value("parent") = node.Parent.DisplayName
		      End If
		      
		      matches.Add(match)
		    ElseIf matches.Count >= maxResults Then
		      truncated = True
		    End If
		  End If
		  
		  // Recurse into children.
		  For Each child As XKNode In node.Children
		    SearchNodeForPattern(child, pattern, matches, matchCount, maxResults, truncated)
		    If truncated And matches.Count >= maxResults Then Return
		  Next child
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E732074686520706174682066756C6C20706174682074686520646F637365742066696C652E
		Private Function GetDocsetPath() As String
		  /// Returns the full path to the docset folder in the app resources.
		  ///
		  /// The docset is expected to be at:
		  /// SpecialFolder.Resources/Xojo 2025r3.docset/
		  ///
		  /// In a future version, this could be extended to support multiple docsets
		  /// or download docsets on demand based on the project's Xojo version.
		  ///
		  /// Returns the docset path or empty string if not found.

		  Var resources As FolderItem = SpecialFolder.Resources
		  If resources = Nil Or Not resources.Exists Then Return ""

		  // Look for the Xojo docset folder.
		  Var docsetFolder As FolderItem = resources.Child("Xojo 2025r3.docset")
		  If docsetFolder = Nil Or Not docsetFolder.Exists Then Return ""

		  Return docsetFolder.NativePath
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 457865637574657320746865207365617263682064C6F6373207646F6F6C0746F207365617260436820584EFBFBD6A6F20646F63756D656E746174C96F6E2E
		Private Function ExecuteSearchDocs(arguments As JSONItem) As MCPToolResult
		  /// Executes the SearchDocs tool to search Xojo documentation.
		  ///
		  /// This tool searches the Dash docset database for documentation entries
		  /// matching the query, and optionally retrieves the HTML content.
		  ///
		  /// Parameters (from arguments):
		  /// - query (String, optional): Search term to find in the documentation.
		  /// - maxResults (Integer, optional): Max results to return. Default: 10.
		  /// - entryPath (String, optional): If provided, returns HTML content for this entry.
		  ///
		  /// Returns an MCPToolResult containing the search results or HTML content.

		  Var result As New MCPToolResult

		  Try
		    // Get the docset path.
		    Var docsetPath As String = GetDocsetPath()
		    If docsetPath = "" Then
		      result.IsError = True
		      result.AddText("Error: Xojo documentation docset not found. Ensure it is installed in the app resources.")
		      Return result
		    End If

		    // Build paths to the SQLite index and documents folder.
		    Var indexPath As String = docsetPath + "/Contents/Resources/docSet.dsidx"
		    Var docsPath As String = docsetPath + "/Contents/Resources/Documents/"

		    // Check if entryPath is provided - if so, return Markdown content.
		    Var entryPath As String = ""
		    If arguments <> Nil And arguments.HasKey("entryPath") Then
		      entryPath = arguments.Value("entryPath").StringValue.Trim
		    End If

		    If entryPath <> "" Then
		      // Get the sections parameter (default to "overview" for API pages).
		      Var sections As String = "overview"
		      If arguments <> Nil And arguments.HasKey("sections") Then
		        sections = arguments.Value("sections").StringValue.Trim.Lowercase
		      End If

		      // Get the member parameter (for fetching a specific property/method/event).
		      Var member As String = ""
		      If arguments <> Nil And arguments.HasKey("member") Then
		        member = arguments.Value("member").StringValue.Trim
		      End If

		      // Return Markdown content for the specified entry.
		      Return GetDocumentContent(docsPath, entryPath, sections, member)
		    End If

		    // Get query parameter (required for search mode).
		    Var query As String = ""
		    If arguments <> Nil And arguments.HasKey("query") Then
		      query = arguments.Value("query").StringValue.Trim
		    End If

		    If query = "" Then
		      result.IsError = True
		      result.AddText("Error: Either 'query' or 'entryPath' parameter is required.")
		      Return result
		    End If

		    // Get maxResults option.
		    Var maxResults As Integer = 10
		    If arguments <> Nil And arguments.HasKey("maxResults") Then
		      maxResults = arguments.Value("maxResults").IntegerValue
		      If maxResults < 1 Then maxResults = 10
		      If maxResults > 50 Then maxResults = 50
		    End If

		    // Open the docset SQLite database.
		    Var db As New SQLiteDatabase
		    db.DatabaseFile = New FolderItem(indexPath, FolderItem.PathModes.Native)
		    Try
		      db.Connect
		    Catch dbError As DatabaseException
		      result.IsError = True
		      result.AddText("Error: Could not open docset index database: " + dbError.Message)
		      Return result
		    End Try

		    // Search for entries matching the query.
		    // We search the name field and exclude entries with "Copy to clipboard" artifacts.
		    Var sql As String = "SELECT DISTINCT name, type, path FROM searchIndex " + _
		    "WHERE name LIKE ? AND name NOT LIKE '%Copy to clipboard%' " + _
		    "ORDER BY " + _
		    "CASE WHEN name = ? THEN 0 " + _
		    "WHEN name LIKE ? THEN 1 " + _
		    "ELSE 2 END, " + _
		    "LENGTH(name), name " + _
		    "LIMIT ?"

		    Var searchPattern As String = "%" + query + "%"
		    Var exactMatch As String = query
		    Var startsWithPattern As String = query + "%"

		    Var rows As RowSet = db.SelectSQL(sql, searchPattern, exactMatch, startsWithPattern, maxResults)

		    // Build the results.
		    Var entriesArr() As JSONItem
		    Var entryCount As Integer = 0

		    While rows <> Nil And Not rows.AfterLastRow
		      Var entry As New JSONItem
		      Var name As String = rows.Column("name").StringValue

		      // Clean up the name (remove any remaining "Copy to clipboard" text).
		      name = name.ReplaceAll("Copy to clipboard", "").Trim

		      entry.Value("name") = name
		      entry.Value("type") = rows.Column("type").StringValue

		      // Get the path and remove any anchor fragments for cleaner display.
		      Var path As String = rows.Column("path").StringValue
		      Var anchorPos As Integer = path.IndexOf("#")
		      If anchorPos >= 0 Then
		        path = path.Left(anchorPos)
		      End If
		      entry.Value("path") = path

		      entriesArr.Add(entry)
		      entryCount = entryCount + 1
		      rows.MoveToNextRow
		    Wend

		    db.Close

		    // Build output JSON.
		    Var output As New JSONItem
		    output.Value("query") = query
		    output.Value("resultCount") = entryCount

		    // Build entries JSON array.
		    Var entriesJson As New JSONItem
		    For Each item As JSONItem In entriesArr
		      entriesJson.Add(item)
		    Next item
		    output.Value("entries") = entriesJson

		    // Build header.
		    Var header As String = "Documentation search: """ + query + """" + Chr(10)
		    header = header + "Found: " + Str(entryCount) + " entries" + Chr(10)
		    If entryCount > 0 Then
		      header = header + "Use SearchDocs with entryPath parameter to retrieve content." + Chr(10)
		    End If
		    header = header + Chr(10)

		    result.AddText(header + output.ToString)
		    Return result

		  Catch e As RuntimeException
		    result.IsError = True
		    result.AddText("Error: " + e.Message)
		    Return result
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E732074686520636F6E74656E74206F66206120646F63756D656E746174696F6E20656E7472792061732070726F636573736564204D61726B646F776E2E
		Private Function GetDocumentContent(docsPath As String, entryPath As String, sections As String = "overview", member As String = "") As MCPToolResult
		  /// Returns the content of a documentation entry as processed Markdown.
		  ///
		  /// Parses the HTML documentation file, strips navigation/chrome elements,
		  /// and converts to clean Markdown for efficient LLM consumption.
		  ///
		  /// - docsPath: The base path to the Documents folder in the docset.
		  /// - entryPath: The relative path to the documentation file.
		  /// - sections: Controls content filtering for API pages:
		  ///   - "overview" (default): Returns description + tables only, excludes detailed descriptions.
		  ///   - "full": Returns all content including detailed descriptions.
		  ///   Topic/guide pages always return full content regardless of this parameter.
		  /// - member: If provided, returns only the documentation for this specific property/method/event.
		  ///
		  /// Returns an MCPToolResult containing the Markdown content.

		  Var result As New MCPToolResult

		  Try
		    // Security check: Ensure the path doesn't try to escape the docs folder.
		    If entryPath.IndexOf("..") >= 0 Then
		      result.IsError = True
		      result.AddText("Error: Invalid entry path.")
		      Return result
		    End If

		    // Build the full path.
		    Var fullPath As String = docsPath + entryPath

		    // Remove any URL fragment (anchor) from the path.
		    Var anchorPos As Integer = fullPath.IndexOf("#")
		    If anchorPos >= 0 Then
		      fullPath = fullPath.Left(anchorPos)
		    End If

		    // Load the file.
		    Var docFile As New FolderItem(fullPath, FolderItem.PathModes.Native)
		    If docFile = Nil Or Not docFile.Exists Then
		      result.IsError = True
		      result.AddText("Error: Documentation file not found: " + entryPath)
		      Return result
		    End If

		    // Read the HTML content.
		    Var stream As TextInputStream = TextInputStream.Open(docFile)
		    Var htmlContent As String = stream.ReadAll
		    stream.Close

		    // Preprocess HTML to fix code block language classes.
		    // Sphinx uses <div class="highlight-xojo"> but HTMLKit expects <pre class="language-xojo">.
		    htmlContent = PreprocessXojoDocsHTML(htmlContent)

		    // Parse the HTML.
		    Var doc As New HTMLDocument
		    doc.Parse(htmlContent)

		    If doc.Root = Nil Then
		      result.IsError = True
		      result.AddText("Error: Failed to parse HTML document.")
		      Return result
		    End If

		    // If a specific member is requested, handle it separately.
		    If member <> "" Then
		      Return GetMemberDocumentation(doc, entryPath, member)
		    End If

		    // Configure the Markdown conversion context with exclusions.
		    Var context As New MarkdownContext

		    // Exclude navigation and UI chrome elements.
		    context.AddExcludedElement("nav", "button", "svg", "footer", "form", "input")

		    // Exclude Sphinx/Read the Docs navigation classes.
		    // Note: Be specific - do NOT use "wy-nav-*" as it matches "wy-nav-content" (the main content container).
		    context.AddExcludedClass("wy-nav-side", "wy-nav-top", "wy-side-scroll", "wy-side-nav-search")
		    context.AddExcludedClassPattern("wy-menu-*", "wy-breadcrumbs*", "rst-footer*")
		    context.AddExcludedClass("wy-form", "copybtn", "forsearch")
		    context.AddExcludedClass("toctree-l1", "toctree-l2", "toctree-l3", "toctree-l4")
		    context.AddExcludedClass("caption", "icon", "fa", "fa-bars", "fa-arrow-circle-left", "fa-arrow-circle-right")

		    // Exclude by role attribute.
		    context.AddExcludedRole("navigation", "contentinfo", "search")

		    // Remove internal documentation links (they point to other docset files).
		    context.RemoveLinks = True

		    // Determine if this is an API reference page (has structured sections).
		    // API pages are in the "api/" folder and have standardized section IDs.
		    Var isAPIPage As Boolean = entryPath.BeginsWith("api/")

		    // For API pages in "overview" mode, exclude the detailed description sections.
		    // These sections contain verbose explanations that can be 30-40K+ characters.
		    // The overview sections (description, properties, methods, events tables) are much smaller.
		    Var modeInfo As String = ""
		    If isAPIPage And sections <> "full" Then
		      // Exclude the detailed description sections by ID.
		      context.AddExcludedID("property-descriptions", "method-descriptions", "event-descriptions")
		      modeInfo = " (overview mode - use sections='full' for detailed descriptions, or member='Name' for specific member)"
		    ElseIf isAPIPage Then
		      modeInfo = " (full mode)"
		    End If

		    // Convert to Markdown.
		    Var markdown As String = HTMLMarkdownConverter.FromHTML(doc, context)

		    If markdown.Trim = "" Then
		      result.IsError = True
		      result.AddText("Error: Markdown conversion produced empty result.")
		      Return result
		    End If

		    // Return the Markdown content with a header.
		    Var header As String = "# Documentation: " + entryPath + modeInfo + Chr(10) + Chr(10)

		    result.AddText(header + markdown)
		    Return result

		  Catch e As RuntimeException
		    result.IsError = True
		    result.AddText("Error reading documentation: " + e.Message)
		    Return result
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320646F63756D656E746174696F6E20666F72206120737065636966696320636C617373206D656D6265722028706F70657274792C206D6574686F64206F72206576656E74292E
		Private Function GetMemberDocumentation(doc As HTMLDocument, entryPath As String, member As String) As MCPToolResult
		  /// Returns documentation for a specific class member (property, method or event).
		  ///
		  /// Searches for any element whose ID ends with "-{member}" (case-insensitive).
		  /// For example, member="Paint" matches id="desktopcanvas-paint".
		  ///
		  /// The Xojo docs use two patterns:
		  /// 1. <section id="classname-member">...</section> (for some members)
		  /// 2. <hr id="classname-member"> followed by content until next <hr> (for most members)
		  ///
		  /// - doc: The parsed HTML document.
		  /// - entryPath: The documentation entry path (for error messages).
		  /// - member: The member name to find (e.g., "Paint", "Refresh", "Enabled").
		  ///
		  /// Returns an MCPToolResult containing just that member's documentation.

		  Var result As New MCPToolResult
		  Var memberLower As String = member.Lowercase
		  Var targetSuffix As String = "-" + memberLower

		  // Find all elements with an ID attribute in the document.
		  Var allElements() As HTMLNode = doc.Root.NodesWithSelector("[id]")

		  // Search for any element whose ID ends with "-{member}" (case-insensitive).
		  Var targetElement As HTMLNode = Nil
		  Var foundId As String = ""

		  // Also collect available member names for error messages.
		  Var availableMembers() As String

		  For Each element As HTMLNode In allElements
		    Var elementId As String = element.AttributeValue("id")
		    If elementId <> "" Then
		      Var idLower As String = elementId.Lowercase

		      // Check if ID ends with "-{member}" (case-insensitive).
		      If idLower.EndsWith(targetSuffix) Then
		        targetElement = element
		        foundId = elementId
		        // Don't exit - continue collecting available members for potential error message.
		      End If

		      // Collect member names from IDs (for error messages).
		      // Member IDs are like "classname-membername".
		      If elementId.IndexOf("-") > 0 Then
		        Var parts() As String = elementId.Split("-")
		        If parts.Count >= 2 Then
		          Var memberName As String = parts(parts.LastIndex)
		          // Skip generic names and short names.
		          If memberName.Length > 2 And memberName <> "descriptions" And memberName <> "code" Then
		            If availableMembers.IndexOf(memberName) < 0 Then
		              availableMembers.Add(memberName)
		            End If
		          End If
		        End If
		      End If
		    End If
		  Next element

		  // If not found, return an error with available members.
		  If targetElement = Nil Then
		    result.IsError = True

		    Var errorMsg As String = "Error: Member '" + member + "' not found in " + entryPath + "."
		    If availableMembers.Count > 0 Then
		      // Limit to first 20 members to avoid huge error messages.
		      If availableMembers.Count > 20 Then
		        availableMembers.ResizeTo(19)
		        availableMembers.Add("...")
		      End If
		      errorMsg = errorMsg + Chr(10) + "Available members: " + String.FromArray(availableMembers, ", ")
		    End If

		    result.AddText(errorMsg)
		    Return result
		  End If

		  // Found the element. Now extract the content.
		  // Strategy depends on the element type:
		  // - If it's a <section>, use its content directly.
		  // - If it's an <hr>, collect following siblings until the next <hr> with an ID.

		  Var contentHtml As String = ""

		  If targetElement.TagName.Lowercase = "section" Then
		    // It's a section - use its content directly.
		    contentHtml = GetSectionHTML(targetElement)

		  ElseIf targetElement.TagName.Lowercase = "hr" Then
		    // It's an <hr> - collect following siblings until the next <hr> with an ID.
		    contentHtml = GetFollowingSiblingsUntilNextMember(targetElement)

		  Else
		    // Unknown structure - try to use the element itself.
		    contentHtml = GetSectionHTML(targetElement)
		  End If

		  If contentHtml.Trim = "" Then
		    result.IsError = True
		    result.AddText("Error: Could not extract content for member '" + member + "'.")
		    Return result
		  End If

		  // Build a mini HTML document with just our content.
		  Var miniHtml As String = "<html><body>" + contentHtml + "</body></html>"

		  Var miniDoc As New HTMLDocument
		  miniDoc.Parse(miniHtml)

		  If miniDoc.Root = Nil Then
		    result.IsError = True
		    result.AddText("Error: Failed to process member documentation.")
		    Return result
		  End If

		  // Convert to Markdown with minimal exclusions.
		  Var context As New MarkdownContext
		  context.RemoveLinks = True
		  context.AddExcludedElement("button", "svg")
		  context.AddExcludedClass("copybtn", "forsearch")

		  Var markdown As String = HTMLMarkdownConverter.FromHTML(miniDoc, context)

		  If markdown.Trim = "" Then
		    result.IsError = True
		    result.AddText("Error: Member documentation conversion produced empty result.")
		    Return result
		  End If

		  // Return the member documentation with a header.
		  Var header As String = "# " + member + " (from " + entryPath + ")" + Chr(10) + Chr(10)

		  result.AddText(header + markdown)
		  Return result
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6C6C6563747320666F6C6C6F77696E67207369626C696E677320756E74696C20746865206E657874203C68723E2077697468206165A04944206F7220656E64206F6620706172656E742E
		Private Function GetFollowingSiblingsUntilNextMember(startElement As HTMLNode) As String
		  /// Collects following siblings until the next <hr> with an ID or end of parent.
		  ///
		  /// Used for extracting member documentation that follows an <hr id="classname-member">.
		  /// The content typically includes <p> and <blockquote> elements until the next member.

		  If startElement = Nil Or startElement.Parent = Nil Then Return ""

		  Var parent As HTMLNode = startElement.Parent
		  Var siblings() As HTMLNode = parent.Children
		  Var html As String = ""
		  Var foundStart As Boolean = False

		  For Each sibling As HTMLNode In siblings
		    If sibling = startElement Then
		      // Found our starting element - start collecting from the next sibling.
		      foundStart = True
		      Continue For
		    End If

		    If foundStart Then
		      // Check if this is the next member (an <hr> with an ID).
		      If sibling.TagName.Lowercase = "hr" And sibling.AttributeValue("id") <> "" Then
		        // Reached the next member - stop here.
		        Exit For
		      End If

		      // Also stop if we hit a new section.
		      If sibling.TagName.Lowercase = "section" Then
		        Exit For
		      End If

		      // Collect this sibling's HTML.
		      html = html + GetSectionHTML(sibling)
		    End If
		  Next sibling

		  Return html
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5265637572736976656C79206275696C64732048544D4C20737472696E672066726F6D20616E2048544D4C4E6F64652E
		Private Function GetSectionHTML(node As HTMLNode) As String
		  /// Recursively builds HTML string from an HTMLNode.
		  ///
		  /// This recreates the HTML for a subtree so it can be parsed independently.

		  If node = Nil Then Return ""

		  Select Case node.Type
		  Case HTMLNode.Types.Text
		    Return node.Content

		  Case HTMLNode.Types.Comment
		    Return ""

		  Case HTMLNode.Types.Element
		    Var html As String = "<" + node.TagName

		    // Add attributes.
		    For Each key As Variant In node.Attributes_.Keys
		      Var value As String = node.Attributes_.Value(key).StringValue
		      html = html + " " + key.StringValue + "=""" + value.ReplaceAll("""", "&quot;") + """"
		    Next key

		    If node.IsSelfClosing Then
		      html = html + " />"
		    Else
		      html = html + ">"

		      // Process children.
		      For Each child As HTMLNode In node.Children
		        html = html + GetSectionHTML(child)
		      Next child

		      html = html + "</" + node.TagName + ">"
		    End If

		    Return html

		  Else
		    // Root or other types - just process children.
		    Var html As String = ""
		    For Each child As HTMLNode In node.Children
		      html = html + GetSectionHTML(child)
		    Next child
		    Return html

		  End Select
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 50726570726F63657373657320586F6A6F20646F63756D656E746174696F6E2048544D4C20746F2066697820636F646520626C6F636B206C616E677561676520636C61737365732E
		Private Function PreprocessXojoDocsHTML(html As String) As String
		  /// Preprocesses Xojo documentation HTML to fix code block language classes.
		  ///
		  /// The Sphinx-generated docs use <div class="highlight-xojo"> but HTMLKit's
		  /// Markdown converter expects <pre class="language-xojo">. This method
		  /// transforms the HTML so language detection works correctly.
		  ///
		  /// - html: The raw HTML content.
		  /// Returns the preprocessed HTML.

		  // Replace Sphinx highlight patterns with standard language-* patterns.
		  // Pattern: <div class="highlight-LANG notranslate"><div class="highlight"><pre
		  // We add language-LANG to the <pre> tag.

		  // Handle common languages found in Xojo docs.
		  Var languages() As String = Array("xojo", "json", "xml", "html", "css", "javascript", "python", "ruby", "bash", "shell", "sql")

		  For Each lang As String In languages
		    // Find pattern: class="highlight-LANG and add language class to following <pre>
		    Var searchPattern As String = "class=""highlight-" + lang + " notranslate""><div class=""highlight""><pre"
		    Var replacePattern As String = "class=""highlight-" + lang + " notranslate""><div class=""highlight""><pre class=""language-" + lang + """"
		    html = html.ReplaceAll(searchPattern, replacePattern)

		    // Also handle case without notranslate.
		    searchPattern = "class=""highlight-" + lang + """><div class=""highlight""><pre"
		    replacePattern = "class=""highlight-" + lang + """><div class=""highlight""><pre class=""language-" + lang + """"
		    html = html.ReplaceAll(searchPattern, replacePattern)
		  Next lang

		  Return html
		End Function
	#tag EndMethod


	#tag Note, Name = About
		BuiltInTools Module
		
		This module contains implementations for Zotto's built-in tools. Built-in tools are
		native Xojo functions that don't require external MCP server processes.
		
		Built-in tools are registered in the database with:
		- built_in = 1
		- is_mcp_server = 0
		- can_delete = 0
		
		Tool Routing:
		MCPRegistry.ExecuteTool() checks IsBuiltInTool() and routes to this module's
		ExecuteTool() method, which dispatches to the appropriate handler.
		
		Adding New Built-in Tools:
		1. Add a case in ExecuteTool() to route to your handler
		2. Implement the handler function (e.g., ExecuteMyTool)
		3. Register the tool parameters in MCPRegistry.RegisterBuiltInTool()
		4. Add initialization in DatabaseManager.InitializeDefaultTools()
		
	#tag EndNote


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
	#tag EndViewBehavior
End Module
#tag EndModule
