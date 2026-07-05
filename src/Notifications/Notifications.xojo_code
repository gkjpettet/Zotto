#tag Module
Protected Module Notifications
	#tag Constant, Name = APPEARANCE_CHANGED, Type = String, Dynamic = False, Default = \"App.AppearanceChanged", Scope = Protected, Description = 546865204F5320686173207377697463686564206265747765656E206C6967687420616E64206461726B206D6F6465206F722074686520616363656E7420636F6C6F757220686173206368616E6765642E
	#tag EndConstant

	#tag Constant, Name = IDE_CONNECTED, Type = String, Dynamic = False, Default = \"IDE.Connected", Scope = Protected, Description = 5A6F74746F20686173207375636365737366756C6C7920636F6E6E656374656420746F20746865205A6F6A6F204944452E
	#tag EndConstant

	#tag Constant, Name = IDE_DISCONNECTED, Type = String, Dynamic = False, Default = \"IDE.Disconnected", Scope = Protected, Description = 5A6F74746F2068617320646973636F6E6E65637465642066726F6D20746865205A6F6A6F204944452E
	#tag EndConstant

	#tag Constant, Name = IDE_ERROR, Type = String, Dynamic = False, Default = \"IDE.Error", Scope = Protected, Description = 416E206572726F72206F63637572726564207769746820746865204944452063E6F6E6E656374696F6E2
	#tag EndConstant

	#tag Constant, Name = IDE_PROJECT_SELECTED, Type = String, Dynamic = False, Default = \"IDE.ProjectSelected", Scope = Protected, Description = 41206E65772070726F6A65637420686173206265656E2073656C656374656420696E2074686520586F6A6F204944452E
	#tag EndConstant

	#tag Constant, Name = MODEL_CHANGED, Type = String, Dynamic = False, Default = \"Model.Changed", Scope = Protected, Description = 546865206D6F64656C206F722070726F766964657220686173206265656E206368616E67656420696E2073657474696E67732E
	#tag EndConstant

	#tag Constant, Name = THEME_CHANGED, Type = String, Dynamic = False, Default = \"Theme.Changed", Scope = Protected, Description = 546865207468656D65206861732 0636861 6E6765642028636F6C6F7273206F722061637469766520746 8656D 65292E
	#tag EndConstant

	#tag Constant, Name = CONTEXT_WARNING, Type = String, Dynamic = False, Default = \"Context.Warning", Scope = Protected, Description = 546865636F6E7465787420757361676520686173206578636565646564207468652077617261696E67207468726573686F6C642E
	#tag EndConstant

	#tag Constant, Name = COMPACTION_STARTED, Type = String, Dynamic = False, Default = \"Compaction.Started", Scope = Protected, Description = 436F6E766572736174696F6E20636F6D706163746F6E20686173206265676E2E
	#tag EndConstant

	#tag Constant, Name = COMPACTION_COMPLETE, Type = String, Dynamic = False, Default = \"Compaction.Complete", Scope = Protected, Description = 436F6E766572736174696F6E20636F6D706163746E20636F6D706C65746564207375636365737366756C6C79
	#tag EndConstant

	#tag Constant, Name = COMPACTION_FAILED, Type = String, Dynamic = False, Default = \"Compaction.Failed", Scope = Protected, Description = 436F6E766572736174696F6E20636F6D706163746E206661696C65642077697468206E206572726F722E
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
	#tag EndViewBehavior
End Module
#tag EndModule
