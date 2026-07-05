#tag Class
Protected Class CustomApp
Inherits DesktopApplication
Implements NotificationListener
	#tag Event
		Sub AppearanceChanged()
		  // Notify listeners that the appearance has changed.
		  NotificationCentre.Send(Self, Notifications.APPEARANCE_CHANGED)
		  
		  RaiseEvent AppearanceChanged
		  
		End Sub
	#tag EndEvent

	#tag Event
		Sub Opening()
		  mVersion = New SemanticVersion(MajorVersion, MinorVersion, BugVersion)
		  
		  RaiseEvent Opening
		  
		End Sub
	#tag EndEvent


	#tag Method, Flags = &h0
		Sub NotificationReceived(n As Notification)
		  /// Part of the NotificationListener interface.
		  
		  RaiseEvent NotificationReceived(n)
		End Sub
	#tag EndMethod


	#tag Hook, Flags = &h0, Description = 43616C6C6564207768656E20612075736572207377697463686573206265747765656E206C6967687420616E64206461726B206D6F6465206F72207768656E2074686520616363656E7420636F6C6F72206368616E6765732E
		Event AppearanceChanged()
	#tag EndHook

	#tag Hook, Flags = &h0, Description = 54686520617070206861732072656365697665642061206E6F74696669636174696F6E2E
		Event NotificationReceived(n As Notification)
	#tag EndHook

	#tag Hook, Flags = &h0, Description = 54686520617070206973206F70656E696E672E200A54686520604F70656E696E6760206576656E7420697320746865206669727374206576656E742063616C6C6564207768656E20796F757220617070207374617274732E0A546865206041637469766174656460206576656E742069732063616C6C65642061667465722074686520604F70656E696E6760206576656E742E
		Event Opening()
	#tag EndHook


	#tag Property, Flags = &h21, Description = 4261636B696E67206669656C6420666F72206053656D616E74696356657273696F6E602E
		Private mVersion As SemanticVersion
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206170706C69636174696F6E206E616D652E
		Name As String
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0, Description = 546865206170706C69636174696F6E27732076657273696F6E2E
		#tag Getter
			Get
			  Return mVersion
			End Get
		#tag EndGetter
		Version As SemanticVersion
	#tag EndComputedProperty


	#tag ViewBehavior
		#tag ViewProperty
			Name="ProcessID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Name"
			Visible=false
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Index"
			Visible=false
			Group="ID"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Super"
			Visible=false
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Left"
			Visible=false
			Group="Position"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Top"
			Visible=false
			Group="Position"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowAutoQuit"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowHiDPI"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="BugVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Copyright"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Description"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="LastWindowIndex"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MajorVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MinorVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="NonReleaseVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="RegionCode"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="StageCode"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Version"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="string"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="_CurrentEventTime"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
