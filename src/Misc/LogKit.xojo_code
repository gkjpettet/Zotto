#tag Module
Protected Module LogKit
	#tag Method, Flags = &h1, Description = 436C6561727320746865206C6F672066696C652E
		Protected Sub Clear()
		  /// Clears the log file.
		  
		  Try
		    mDB.ExecuteSQL("DELETE FROM Logs;")
		  Catch e As DatabaseException
		    e.Message = "Unable to clear the Logs table: " + e.Message
		    Raise e
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 436C6F73657320616E79206F70656E20646174616261736520636F6E6E656374696F6E2E
		Protected Sub Close()
		  /// Closes any open database connection.
		  
		  If mDB <> Nil Then
		    mDB.Close
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 437265617465732061206E6577206C6F672066696C652061742074686520737065636966696564206C6F636174696F6E2E204966207468652066696C6520616C7265616479206578697374732069742069732064656C657465642E
		Protected Sub Create(logFile As FolderItem)
		  /// Creates a new log file at the specified location. If the file already exists it is deleted.
		  
		  // Sanity checks.
		  If logFile = Nil Then
		    Raise New InvalidArgumentException("Cannot create log file as `logFile` is Nil.")
		  ElseIf logFile.IsFolder Then
		    Raise New InvalidArgumentException("Cannot create log file as `logFile` is a folder, not a file.")
		  End If
		  
		  // Connect the file to the database.
		  mDB = New SQLiteDatabase
		  Try
		    mDB.DatabaseFile = logFile
		    mDB.CreateDatabase
		  Catch e As DatabaseException
		    Raise New DatabaseException("Unable to create new logging database: " + e.Message)
		  End Try
		  
		  // Create the logging table.
		  Try
		    mDB.ExecuteSQL(CREATE_SQL)
		  Catch e As DatabaseException
		    Raise New DatabaseException("An error occurred whilst trying to create the `Logs` table.")
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4C6F67732074686520706173736564206572726F72206D6573736167652E2052616973657320612072756E74696D6520657863657074696F6E206966204C6F674B697420686173206E6F74206265656E20696E697469616C697365642E
		Protected Sub Error(message As String)
		  /// Logs the passed error message.
		  /// Raises a runtime exception if LogKit has not been initialised.
		  
		  Var row As New DatabaseRow
		  row.Column("message") = message
		  row.Column("type") = MessageTypes.Error
		  row.Column("timestamp") = DateTime.Now.SQLDateTime
		  
		  Try
		    mDB.AddRow("Logs", row)
		  Catch e As DatabaseException
		    e.Message = "Unable to add row to LogKit database: " + e.Message
		    Raise e
		    
		  Catch e As NilObjectException
		    e.Message = "The LogKit database is Nil."
		    Raise e
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4C6F67732074686520706173736564206E6F726D616C206D6573736167652E2052616973657320612072756E74696D6520657863657074696F6E206966204C6F674B697420686173206E6F74206265656E20696E697469616C697365642E
		Protected Sub Normal(message As String)
		  /// Logs the passed normal message.
		  /// Raises a runtime exception if LogKit has not been initialised.
		  
		  Var row As New DatabaseRow
		  row.Column("message") = message
		  row.Column("type") = MessageTypes.Normal
		  row.Column("timestamp") = DateTime.Now.SQLDateTime
		  
		  Try
		    mDB.AddRow("Logs", row)
		  Catch e As DatabaseException
		    e.Message = "Unable to add row to LogKit database: " + e.Message
		    Raise e
		    
		  Catch e As NilObjectException
		    e.Message = "The LogKit database is Nil."
		    Raise e
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4F70656E732074686520706173736564204C6F67676572206C6F672066696C652E2057696C6C20726169736520616E20657863657074696F6E2075706F6E206661696C7572652E
		Protected Sub Open(logFile As FolderItem)
		  /// Opens the passed Logger log file.
		  /// Will raise an exception upon failure.
		  
		  // Sanity checks.
		  If logFile = Nil Then
		    Raise New InvalidArgumentException("Cannot open log file as `logFile` is Nil.")
		  ElseIf logFile.IsFolder Then
		    Raise New InvalidArgumentException("Cannot open log file as `logFile` is a folder, not a file.")
		  End If
		  
		  If Not logFile.Exists Then
		    Create(logFile)
		    Return
		  End If
		  
		  // Try to connect to the database file.
		  mDB = New SQLiteDatabase
		  Try
		    mDB.DatabaseFile = logFile
		    mDB.Connect
		  Catch e As DatabaseException
		    Raise New InvalidArgumentException("Unable to connect to `logFile`: " + e.Message + ".")
		  End Try
		  
		  // Check for a `Logs` table.
		  Var tables As RowSet = mDB.Tables
		  Var logsTablePresent As Boolean = False
		  Try
		    For Each row As DatabaseRow In tables
		      If row.ColumnAt(0).StringValue = "Logs" Then
		        logsTablePresent = True
		        Exit
		      End If
		    Next row
		    tables.Close
		  Catch e As NilObjectException
		    Raise New InvalidArgumentException("The `logFile` database does not contains a `Log` table.")
		  End Try
		  
		  // Check for the required columns in the `Logs` table.
		  Try
		    Var columns As RowSet = mDB.TableColumns("Logs")
		    Var requiredColumns() As String = Array("id", "message", "type", "timestamp")
		    For Each column As DatabaseRow In columns
		      Var name As String = column.Column("ColumnName").StringValue
		      Var fieldType As Integer = column.Column("FieldType").IntegerValue
		      Select Case name
		      Case "id"
		        If fieldType <> 19 And fieldType <> 3 Then
		          Raise New InvalidArgumentException("`Logs.id` should be an integer.")
		        Else
		          requiredColumns.RemoveAt(requiredColumns.IndexOf("id"))
		        End If
		        
		      Case "message"
		        If fieldType <> 18 And fieldType <> 5 Then
		          Raise New InvalidArgumentException("`Logs.message` should be a string.")
		        Else
		          requiredColumns.RemoveAt(requiredColumns.IndexOf("message"))
		        End If
		        
		      Case "type"
		        If fieldType <> 19 And fieldType <> 3 Then
		          Raise New InvalidArgumentException("`Logs.type` should be an integer.")
		        Else
		          requiredColumns.RemoveAt(requiredColumns.IndexOf("type"))
		        End If
		        
		      Case "timestamp"
		        If fieldType <> 18 And fieldType <> 5 Then
		          Raise New InvalidArgumentException("`Logs.timestamp` should be a string.")
		        Else
		          requiredColumns.RemoveAt(requiredColumns.IndexOf("timestamp"))
		        End If
		        
		      Else
		        Raise New InvalidArgumentException("Unexpected column `" + name + "` in the `Logs` table.")
		      End Select
		    Next column
		    
		    If requiredColumns.Count > 0 Then
		      Raise New InvalidArgumentException("The `Logs` table is missing " + requiredColumns.Count.ToString + " required columns.")
		    End If
		  Catch e As DatabaseException
		    Raise New InvalidArgumentException("A database error occurred whilst validating the columns in the `Logs` table.")
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4C6F67732074686520706173736564207761726E696E67206D6573736167652E2052616973657320612072756E74696D6520657863657074696F6E206966204C6F674B697420686173206E6F74206265656E20696E697469616C697365642E
		Protected Sub Warning(message As String)
		  /// Logs the passed warning message.
		  /// Raises a runtime exception if LogKit has not been initialised.
		  
		  Var row As New DatabaseRow
		  row.Column("message") = message
		  row.Column("type") = MessageTypes.Warning
		  row.Column("timestamp") = DateTime.Now.SQLDateTime
		  
		  Try
		    mDB.AddRow("Logs", row)
		  Catch e As DatabaseException
		    e.Message = "Unable to add row to LogKit database: " + e.Message
		    Raise e
		    
		  Catch e As NilObjectException
		    e.Message = "The LogKit database is Nil."
		    Raise e
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4C6F67732074686520706173736564206D657373616765206F66207468652073706563696669656420747970652E2052616973657320612072756E74696D6520657863657074696F6E206966204C6F674B697420686173206E6F74206265656E20696E697469616C697365642E
		Protected Sub Write(message As String, type As LogKit.MessageTypes)
		  /// Logs the passed message of the specified type.
		  /// Raises a runtime exception if LogKit has not been initialised.
		  
		  Var row As New DatabaseRow
		  row.Column("message") = message
		  row.Column("type") = Integer(type)
		  row.Column("timestamp") = DateTime.Now.SQLDateTime
		  
		  Try
		    mDB.AddRow("Logs", row)
		  Catch e As DatabaseException
		    e.Message = "Unable to add row to LogKit database: " + e.Message
		    Raise e
		    
		  Catch e As NilObjectException
		    e.Message = "The LogKit database is Nil."
		    Raise e
		  End Try
		  
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21, Description = 5468652053514C697465206461746162617365207573656420666F72206C6F6767696E672E
		Private mDB As SQLiteDatabase
	#tag EndProperty


	#tag Constant, Name = CREATE_SQL, Type = String, Dynamic = False, Default = \"CREATE TABLE \"Logs\" (\n\"id\" INTEGER UNIQUE PRIMARY KEY\x2C\n\"message\" TEXT NOT NULL\x2C\n\"type\" INTEGER NOT NULL\x2C\n\"timestamp\" TEXT NOT NULL\n);", Scope = Private
	#tag EndConstant


	#tag Enum, Name = MessageTypes, Type = Integer, Flags = &h1
		Normal = 0
		  Warning = 1
		Error = 2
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
	#tag EndViewBehavior
End Module
#tag EndModule
