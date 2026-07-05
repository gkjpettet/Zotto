#tag Interface
Protected Interface LLMStreamConnection
	#tag Method, Flags = &h0, Description = 43616E63656C7320746869732073747265616D20636F6E6E656374696F6E20616E6420646973636F6E6E656374732066726F6D204F6C6C616D612E20546869732069732063616C6C6564207768656E20746865207573657220636C69636B73207468652073746F7020627574746F6E2E
		Sub Cancel()
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732054727565206966207468697320636F6E6E656374696F6E206973207573696E6720746865207370656369666965642064656C65676174652E
		Function HasDelegate(handler As LLMStreamDelegate) As Boolean
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 496E6974696174657320746865206173796E6368726F6E6F757320726571756573742E
		Sub Send()
		  
		End Sub
	#tag EndMethod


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
End Interface
#tag EndInterface
