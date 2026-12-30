--!strict

local Contract = {}

Contract.APP_NAME = "My Solar Roblox Simulator"
Contract.PHASE_LABEL = "Phase 1 — Project Foundation"
Contract.MOCK_LABEL = "DEMO DATA — NOT FINANCIAL OUTPUT"

Contract.Screens = table.freeze({
	Configuration = "Configuration",
	Visualisation = "Visualisation",
	Results = "Results",
	Scenarios = "Scenarios",
})

Contract.ScreenOrder = table.freeze({
	Contract.Screens.Configuration,
	Contract.Screens.Visualisation,
	Contract.Screens.Results,
	Contract.Screens.Scenarios,
})

Contract.Placeholder = table.freeze({
	ReadyMessage = "Phase 1 UI shell ready. Configuration, visualisation and results are placeholders only.",
	GenerateMessage = "Generate Solar Farm is a placeholder in Phase 1. Solar farm generation is not implemented.",
	ConfigurationNote = "Configuration fields are placeholders. Field definitions (data type, unit, valid range, enums) remain TBD until owner approval.",
	VisualisationNote = "Solar farm generation and 3D visualisation are not implemented in Phase 1.",
	ResultsNote = "No financial results are calculated or displayed in Roblox. Financial assessment remains exclusively in the separate web calculator.",
	ScenariosNote = "Scenario management is not implemented in Phase 1.",
	ServerMessage = "Phase 1 placeholder configuration state. Registry loading and validation are not implemented.",
})

Contract.VisualFieldPlaceholders = table.freeze({
	{ id = "panel_count", label = "Panel count", status = "TBD — pending owner definition" },
	{ id = "panel_rating_wp", label = "Panel rating", status = "TBD — pending owner definition" },
	{ id = "land_area_ha", label = "Land area", status = "TBD — pending owner definition" },
	{ id = "array_spacing_m", label = "Array spacing", status = "TBD — pending owner definition" },
	{ id = "panel_orientation", label = "Panel orientation", status = "TBD — pending owner definition" },
	{ id = "farm_layout", label = "Farm layout", status = "TBD — pending owner definition" },
})

return table.freeze(Contract)
