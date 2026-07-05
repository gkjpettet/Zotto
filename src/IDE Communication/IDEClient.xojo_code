#tag Class
Protected Class IDEClient
	#tag Method, Flags = &h21, Description = 436C65616E7320757020736F636B657420636F6E6E656374696F6E20616E64207265736574732073746174652E
		Private Sub Cleanup()
		  /// Cleans up socket connection and resets state.
		  
		  If mSocket <> Nil Then
		    RemoveHandler mSocket.Connected, AddressOf HandleSocketConnected
		    RemoveHandler mSocket.DataAvailable, AddressOf HandleSocketDataAvailable
		    RemoveHandler mSocket.Error, AddressOf HandleSocketError
		    
		    If mSocket.IsConnected Then
		      mSocket.Close
		    End If
		    
		    mSocket = Nil
		  End If
		  
		  mIsConnected = False
		  mCurrentState = IDEConnectionState.Disconnected
		  mResponseBuffer = ""
		  mPendingResponses = New Dictionary
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 417474656D70747320746F20636F6E6E65637420746F2074686520586F6A6F204944452076696120495043536F636B65742E2052657475726E732054727565206966207375636365737366756C2E
		Function Connect() As Boolean
		  /// Attempts to connect to the Xojo IDE via IPCSocket.
		  /// Returns True if successful.
		  
		  System.DebugLog("IDEClient.Connect: Starting connection attempt...")
		  
		  // Bail if already fully connected.
		  If mIsConnected Then
		    System.DebugLog("IDEClient.Connect: Already connected")
		    Return True
		  End If
		  
		  // Check if we have a socket already connected (from IsIDERunning).
		  If mSocket <> Nil And mSocket.IsConnected Then
		    System.DebugLog("IDEClient.Connect: Using existing connected socket from IsIDERunning")
		  Else
		    // Need to create a new connection.
		    mCurrentState = IDEConnectionState.Connecting
		    
		    // Create and configure the socket.
		    mSocket = New IPCSocket
		    AddHandler mSocket.Connected, AddressOf HandleSocketConnected
		    AddHandler mSocket.DataAvailable, AddressOf HandleSocketDataAvailable
		    AddHandler mSocket.Error, AddressOf HandleSocketError
		    
		    // Set the socket path.
		    mSocket.Path = GetSocketPath

		    System.DebugLog("IDEClient.Connect: Calling mSocket.Connect to " + GetSocketPath)
		    
		    // Attempt to connect.
		    mSocket.Connect
		    
		    // Wait for connection (with timeout).
		    Var startTime As Double = System.Microseconds
		    Var timeoutMicros As Double = CONNECT_TIMEOUT_SECONDS * 1000000
		    
		    While Not mSocket.IsConnected And (System.Microseconds - startTime) < timeoutMicros
		      App.DoEvents(10)
		      
		      // Check for errors.
		      If mCurrentState = IDEConnectionState.Error Then
		        System.DebugLog("IDEClient.Connect: Error state detected during wait loop")
		        Cleanup
		        Return False
		      End If
		    Wend
		    
		    // Check if we connected.
		    If Not mSocket.IsConnected Then
		      System.DebugLog("IDEClient.Connect: Connection timeout after " + Str(CONNECT_TIMEOUT_SECONDS) + " seconds")
		      Cleanup
		      Return False
		    End If
		  End If
		  
		  System.DebugLog("IDEClient.Connect: Socket connected, upgrading to protocol V2...")
		  
		  // Send protocol upgrade request.
		  If Not UpgradeToProtocolV2 Then
		    System.DebugLog("IDEClient.Connect: Failed to upgrade to protocol V2")
		    Cleanup
		    Return False
		  End If
		  
		  mIsConnected = True
		  mCurrentState = IDEConnectionState.Connected
		  
		  System.DebugLog("IDEClient.Connect: Successfully connected and upgraded to V2")
		  
		  // Broadcast connection notification.
		  NotificationCentre.Send(Self, Notifications.IDE_CONNECTED, Nil)
		  
		  Return True
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 44656661756C7420636F6E7374727563746F722E
		Sub Constructor()
		  /// Default constructor.
		  
		  mPendingResponses = New Dictionary
		  mOpenProjects.ResizeTo(-1)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Destructor()
		  /// Ensures cleanup.
		  
		  Disconnect
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 446973636F6E6E656374732066726F6D207468652049444520677261636566756C6C792E
		Sub Disconnect()
		  /// Disconnects from the IDE gracefully.
		  
		  If Not mIsConnected Then Return
		  
		  Cleanup
		  
		  // Broadcast disconnection notification.
		  NotificationCentre.Send(Self, Notifications.IDE_DISCONNECTED, Nil)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 457865637574657320616E204944452073637269707420616E642072657475726E732074686520726573756C742E20466F7220696E7465726E616C207573652028726561642D6F6E6C79207175657269657329206F6E6C792E
		Private Function ExecuteIDEScript(script As String) As String
		  /// Executes an IDE script and returns the result.
		  /// For internal use (read-only queries) only.

		  If Not mIsConnected Then
		    System.DebugLog("IDEClient.ExecuteIDEScript: Not connected, returning empty")
		    Return ""
		  End If

		  System.DebugLog("IDEClient.ExecuteIDEScript: Sending script: " + script)

		  Var response As JSONItem = SendRequest(script)

		  If response = Nil Then
		    System.DebugLog("IDEClient.ExecuteIDEScript: Nil response")
		    Return ""
		  End If

		  System.DebugLog("IDEClient.ExecuteIDEScript: Response: " + response.ToString)

		  // Check for script error.
		  If response.HasKey("response") Then
		    Var responseObj As Variant = response.Value("response")
		    If responseObj IsA JSONItem Then
		      Var responseJSON As JSONItem = JSONItem(responseObj)
		      If responseJSON.HasKey("scriptError") Then
		        Var errArray As JSONItem = responseJSON.Value("scriptError")
		        If errArray IsA JSONItem And errArray.IsArray Then
		          For i As Integer = 0 To errArray.Count - 1
		            Var errItem As JSONItem = errArray.ChildAt(i)
		            If errItem.HasKey("type") Then
		              Var errType As String = errItem.Value("type").StringValue
		              If errType = "scriptCompilerError" Or errType = "scriptRuntimeError" Then
		                System.DebugLog("IDEClient.ExecuteIDEScript error: " + errItem.ToString)
		                Return ""
		              Else
		                System.DebugLog("IDEClient.ExecuteIDEScript warning: " + errItem.ToString)
		              End If
		            End If
		          Next i
		        End If
		        Return ""
		      End If
		    End If
		  End If

		  // Return the response value.
		  If response.HasKey("response") Then
		    Var responseValue As Variant = response.Value("response")

		    Select Case responseValue.Type
		    Case Variant.TypeString
		      Return responseValue.StringValue
		    Case Variant.TypeInt32, Variant.TypeInt64
		      Return Str(responseValue.IntegerValue)
		    Case Variant.TypeDouble, Variant.TypeSingle
		      Return Str(responseValue.DoubleValue)
		    Case Variant.TypeBoolean
		      Return If(responseValue.BooleanValue, "True", "False")
		    Case Variant.TypeObject
		      If responseValue IsA JSONItem Then
		        Return JSONItem(responseValue).ToString
		      Else
		        Return ""
		      End If
		    Else
		      System.DebugLog("IDEClient.ExecuteIDEScript: Unknown response type: " + Str(responseValue.Type))
		      Return ""
		    End Select
		  End If

		  Return ""

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E732074686520706C6174666F726D2D617070726F70726961746520736F636B657420706174682E
		Private Function GetSocketPath() As String
		  /// Returns the platform-appropriate socket path.
		  ///
		  /// This uses the same algorithm as the Xojo IDE to find the IPC path.
		  /// On macOS/Linux, this is typically /tmp/XojoIDE.
		  /// On Windows, this falls back through several locations until it finds
		  /// a writable directory, then appends "XojoIDE".

		  Var parent As FolderItem

		  // Try /tmp first (works on macOS/Linux).
		  Try
		    parent = FolderItem.DriveAt(0).Child("tmp")
		  Catch err As NilObjectException
		    parent = Nil
		  End Try

		  If parent Is Nil Or Not parent.Exists Or Not parent.IsWriteable Then
		    // Try /var/tmp (for some Linux configurations).
		    Try
		      parent = FolderItem.DriveAt(0).Child("var").Child("tmp")
		    Catch err As NilObjectException
		      parent = Nil
		    End Try
		  End If

		  If parent Is Nil Or Not parent.Exists Or Not parent.IsWriteable Then
		    // Fall back to the system temporary folder (Windows typically uses this).
		    Try
		      parent = SpecialFolder.Temporary
		    Catch err As NilObjectException
		      parent = Nil
		    End Try
		  End If

		  If parent Is Nil Or Not parent.Exists Or Not parent.IsWriteable Then
		    // Last resort: use the home folder.
		    Try
		      parent = SpecialFolder.Home
		    Catch err As NilObjectException
		      parent = Nil
		    End Try
		  End If

		  // Append the socket name and return the shell path.
		  Try
		    Return parent.Child(SOCKET_NAME).ShellPath
		  Catch err As NilObjectException
		    Return ""
		  End Try

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320746865206E65787420756E697175652072657175657374207461672E
		Private Function GetNextTag() As String
		  /// Returns the next unique request tag.

		  mNextRequestTag = mNextRequestTag + 1

		  Return "zotto_" + Str(mNextRequestTag - 1)

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520776F726B7370616365207469746C652061742074686520676976656E20696E6465782028302D6261736564292E
		Function GetWindowTitle(index As Integer) As String
		  /// Returns the workspace title at the given index (0-based).
		  
		  Return ExecuteIDEScript("Print WindowTitle(" + Str(index) + ")")
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657320736F636B657420636F6E6E6563746564206576656E742E
		Private Sub HandleSocketConnected(sender As IPCSocket)
		  /// Handles socket connected event.
		  
		  #Pragma Unused sender
		  
		  System.DebugLog("IDEClient: Socket connected")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657320696E636F6D696E6720646174612066726F6D2074686520736F636B657420616E642070617273657320636F6D706C657465204A534F4E206D657373616765732E
		Private Sub HandleSocketDataAvailable(sender As IPCSocket)
		  /// Handles incoming data from the socket and parses complete JSON messages.
		  
		  // Read all available data.
		  mResponseBuffer = mResponseBuffer + sender.ReadAll
		  
		  // Process complete messages (NULL-terminated).
		  Var nullPos As Integer = mResponseBuffer.IndexOf(NULL_TERMINATOR)
		  
		  While nullPos >= 0
		    // Extract the message.
		    Var message As String = mResponseBuffer.Left(nullPos)
		    mResponseBuffer = mResponseBuffer.Middle(nullPos + 1)
		    
		    // Parse JSON response.
		    If message.Trim <> "" Then
		      Try
		        Var response As New JSONItem(message)
		        
		        If response.HasKey("tag") Then
		          Var responseTag As String = response.Value("tag").StringValue
		          mPendingResponses.Value(responseTag) = response
		        End If
		        
		      Catch e As JSONException
		        System.DebugLog("IDEClient: Invalid JSON from IDE: " + e.Message)
		      End Try
		    End If
		    
		    nullPos = mResponseBuffer.IndexOf(NULL_TERMINATOR)
		  Wend
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657320736F636B6574206572726F72732E
		Private Sub HandleSocketError(sender As IPCSocket, e As RuntimeException)
		  /// Handles socket errors.
		  
		  #Pragma Unused sender
		  
		  mCurrentState = IDEConnectionState.Error
		  
		  If e <> Nil Then
		    System.DebugLog("IDEClient: Socket error - Message: '" + e.Message + "', ErrorNumber: " + Str(e.ErrorNumber) + ", Type: " + Introspection.GetType(e).Name)
		  Else
		    System.DebugLog("IDEClient: Socket error (no exception provided)")
		  End If
		  
		  // Broadcast error notification.
		  NotificationCentre.Send(Self, Notifications.IDE_ERROR, Nil)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662074686520586F6A6F20494445206170706561727320746F2062652072756E6E696E672E
		Function IsIDERunning() As Boolean
		  /// Returns True if the Xojo IDE appears to be running.
		  /// If successful, keeps the socket connection open for subsequent Connect() call.
		  
		  System.DebugLog("IDEClient.IsIDERunning: Starting check...")
		  
		  // If we're already connected, the IDE is running.
		  If mIsConnected Then
		    System.DebugLog("IDEClient.IsIDERunning: Already connected, returning True")
		    Return True
		  End If
		  
		  // If we have a pending socket from a previous successful check, IDE is running.
		  If mSocket <> Nil And mSocket.IsConnected Then
		    System.DebugLog("IDEClient.IsIDERunning: Have pending connected socket, returning True")
		    Return True
		  End If
		  
		  // Clean up any existing socket.
		  If mSocket <> Nil Then
		    Cleanup
		  End If
		  
		  // Create socket and try to connect.
		  mSocket = New IPCSocket
		  mSocket.Path = GetSocketPath
		  AddHandler mSocket.Connected, AddressOf HandleSocketConnected
		  AddHandler mSocket.DataAvailable, AddressOf HandleSocketDataAvailable
		  AddHandler mSocket.Error, AddressOf HandleSocketError

		  mCurrentState = IDEConnectionState.Connecting

		  System.DebugLog("IDEClient.IsIDERunning: Attempting connection to " + GetSocketPath)
		  
		  // Attempt to connect.
		  mSocket.Connect
		  
		  // Wait briefly for connection.
		  Var startTime As Double = System.Microseconds
		  Var timeoutMicros As Double = 500000 // 0.5 seconds
		  
		  While Not mSocket.IsConnected And mCurrentState <> IDEConnectionState.Error And _
		    (System.Microseconds - startTime) < timeoutMicros
		    App.DoEvents(10)
		  Wend
		  
		  Var isRunning As Boolean = mSocket.IsConnected
		  
		  System.DebugLog("IDEClient.IsIDERunning: Result - IsConnected: " + If(isRunning, "True", "False") + ", State: " + Str(mCurrentState))
		  
		  // If connection failed, clean up.
		  If Not isRunning Then
		    Cleanup
		  Else
		    // Keep the socket open for Connect() to use.
		    System.DebugLog("IDEClient.IsIDERunning: Keeping socket open for Connect()")
		  End If
		  
		  Return isRunning
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320746865206172726179206F66206F70656E2070726F6A6563747320696E20746865204944452E
		Function OpenProjects() As IDEProject()
		  /// Returns the array of open projects in the IDE.
		  
		  Return mOpenProjects
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 51756572696573207468652049444520666F7220746865206E756D626572206F66206F70656E20776F726B73706163652077696E646F77732E
		Function ProjectCount() As Integer
		  /// Queries the IDE for the number of open workspace windows.
		  
		  Var result As String = ExecuteIDEScript("Print WindowCount.ToString")
		  
		  If result = "" Then Return 0
		  
		  Return Val(result)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 51756572696573207468652049444520666F7220746865206F70656E2070726F6A6563747320616E64207570646174657320746865206361636865642070726F6A656374206C6973742E
		Function RefreshOpenProjects() As Boolean
		  /// Queries the IDE for the open projects and updates the cached project list.
		  /// Returns True if successful.
		  
		  If Not mIsConnected Then
		    LogKit.Warning("IDEClient.RefreshOpenProjects: Not connected")
		    Return False
		  End If
		  
		  // Clear existing projects.
		  mOpenProjects.ResizeTo(-1)
		  
		  // Get the project count.
		  Var count As Integer = ProjectCount
		  
		  // If there are no projects open, we're done.
		  If count = 0 Then Return True
		  
		  // Get each project's title.
		  For i As Integer = 0 To count - 1
		    Var title As String = GetWindowTitle(i)
		    Var project As New IDEProject(i, title)
		    mOpenProjects.Add(project)
		  Next i
		  
		  Return True
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 53656C65637473207468652070726F6A6563742061742074686520676976656E20696E64657820616E64206D616B657320697420746865206163746976652070726F6A6563742E2052657475726E732054727565206966207375636365737366756C2E
		Function SelectProject(index As Integer) As Boolean
		  /// Selects the project at the given index and makes it the active project.
		  /// Returns True if successful.
		  
		  If Not mIsConnected Then Return False
		  
		  // Send the SelectWindow command.
		  // Note: SelectWindow may not return a response value, just acknowledgment.
		  // Use a short timeout since it might not return anything.
		  Var script As String = "SelectWindow(" + index.ToString + ")"
		  Var response As JSONItem = SendRequest(script, 2)
		  
		  If response = Nil Then
		    // SelectWindow might not return a response - continue anyway but log it.
		    LogKit.Warning("IDEClient.SelectProject: Nil response (timeout)")
		  End If
		  
		  // Update the selected project.
		  If index >= 0 And index < mOpenProjects.Count Then
		    // Clear any previous selection.
		    For Each project As IDEProject In mOpenProjects
		      project.IsSelected = False
		    Next project
		    
		    mOpenProjects(index).IsSelected = True
		    mSelectedProject = mOpenProjects(index)
		    
		    // Get the shell path for the selected project.
		    mSelectedProject.ShellPath = ExecuteIDEScript("Print ProjectShellPath")
		  End If
		  
		  // Broadcast project selected notification.
		  NotificationCentre.Send(Self, Notifications.IDE_PROJECT_SELECTED, mSelectedProject)
		  
		  Return True
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656E64732061207265717565737420746F207468652049444520616E6420776169747320666F722074686520726573706F6E73652E
		Private Function SendRequest(script As String, timeoutSeconds As Integer = 10) As JSONItem
		  /// Sends a request to the IDE and waits for the response.
		  /// - script: The IDE Script command to execute.
		  /// - timeoutSeconds: How long to wait for a response (default 10).
		  /// Returns the response JSONItem or Nil on error/timeout.
		  
		  If mSocket = Nil Or Not mSocket.IsConnected Then Return Nil
		  
		  // Generate a unique tag for this request.
		  Var tag As String = GetNextTag
		  
		  // Build the request JSON.
		  Var request As New JSONItem
		  request.Value("script") = script
		  request.Value("tag") = tag
		  
		  // Send the request (NULL-terminated).
		  mSocket.Write(request.ToString + NULL_TERMINATOR)
		  
		  // Wait for the response.
		  Return WaitForResponse(tag, timeoutSeconds)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 55706772616465732074686520636F6E6E656374696F6E20746F2070726F746F636F6C2056322E
		Private Function UpgradeToProtocolV2() As Boolean
		  /// Upgrades the connection to protocol V2.
		  /// Returns True if successful.
		  
		  If mSocket = Nil Or Not mSocket.IsConnected Then Return False
		  
		  // Send the protocol upgrade request.
		  Var upgradeRequest As New JSONItem
		  upgradeRequest.Value("protocol") = 2
		  
		  mSocket.Write(upgradeRequest.ToString + NULL_TERMINATOR)
		  
		  // Wait briefly for the IDE to process the upgrade.
		  // The IDE doesn't send a response to the protocol upgrade, so we just wait a moment.
		  App.DoEvents(100)
		  
		  Return True
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 576169747320666F72206120726573706F6E736520776974682074686520676976656E207461672E
		Private Function WaitForResponse(tag As String, timeoutSeconds As Integer = 10) As JSONItem
		  /// Waits for a response with the given tag.
		  /// Returns the response JSONItem or Nil on timeout.
		  
		  Var startTime As Double = System.Microseconds
		  Var timeoutMicros As Double = timeoutSeconds * 1000000
		  
		  While (System.Microseconds - startTime) < timeoutMicros
		    // Check if we have the response.
		    If mPendingResponses.HasKey(tag) Then
		      Var response As JSONItem = mPendingResponses.Value(tag)
		      mPendingResponses.Remove(tag)
		      Return response
		    End If
		    
		    // Check for socket errors.
		    If mSocket = Nil Or Not mSocket.IsConnected Then
		      Return Nil
		    End If
		    
		    // Allow events to process.
		    App.DoEvents(10)
		  Wend
		  
		  System.DebugLog("IDEClient.WaitForResponse: Timeout waiting for tag=" + tag)
		  
		  Return Nil
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Manages communication with the Xojo IDE via the IDE Communicator V2 protocol.
		
		This class handles:
		- Connecting to the IDE via IPCSocket
		- Sending IDE Script commands and receiving responses
		- Querying open projects
		- Selecting projects
		
		
	#tag EndNote


	#tag ComputedProperty, Flags = &h0, Description = 52657475726E73207468652063757272656E7420636F6E6E656374696F6E2073746174652E
		#tag Getter
			Get
			  Return mCurrentState
			End Get
		#tag EndGetter
		CurrentState As Integer
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 52657475726E7320547275652069662074686520636C69656E74206973207375636365737366756C6C7920636F6E6E656374656420746F20746865204944452E
		#tag Getter
			Get
			  Return mIsConnected
			End Get
		#tag EndGetter
		IsConnected As Boolean
	#tag EndComputedProperty

	#tag Property, Flags = &h21
		Private mCurrentState As Integer = IDEConnectionState.Disconnected
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mIsConnected As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mNextRequestTag As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 496E7465726E616C206361636865206F662070726F6A656374732063757272656E746C79206F70656E20696E2074686520586F6A6F204944452E
		Private mOpenProjects() As IDEProject
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 44696374696F6E617279206F6620746167202D3E204A534F4E4974656D20666F722070656E64696E6720726573706F6E7365732E
		Private mPendingResponses As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mResponseBuffer As String = ""
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mSelectedProject As IDEProject
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mSocket As IPCSocket
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0, Description = 52657475726E73207468652063757272656E746C792073656C65637465642070726F6A6563742C206F72204E696C206966206E6F2070726F6A6563742069732073656C65637465642E
		#tag Getter
			Get
			  Return mSelectedProject
			End Get
		#tag EndGetter
		SelectedProject As IDEProject
	#tag EndComputedProperty


	#tag Constant, Name = CONNECT_TIMEOUT_SECONDS, Type = Double, Dynamic = False, Default = \"5", Scope = Private, Description = 54696D656F757420696E207365636F6E647320666F7220636F6E6E656374696E6720746F20746865204944452E
	#tag EndConstant

	#tag Constant, Name = NULL_TERMINATOR, Type = String, Dynamic = False, Default = \"\x00", Scope = Private, Description = 546865204E554C4C20636861726163746572207573656420746F207465726D696E617465206D657373616765732E
	#tag EndConstant

	#tag Constant, Name = REQUEST_TIMEOUT_SECONDS, Type = Double, Dynamic = False, Default = \"10", Scope = Private, Description = 54696D656F757420696E207365636F6E647320666F722077616974696E6720666F7220726573706F6E7365732E
	#tag EndConstant

	#tag Constant, Name = SOCKET_NAME, Type = String, Dynamic = False, Default = \"XojoIDE", Scope = Private, Description = 546865206E616D65206F662074686520495043536F636B657420666F722074686520586F6A6F204944452E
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
			Name="CurrentState"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="IsConnected"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
