--!strict

local PhysicalConfig = {}

PhysicalConfig.ContractName = "MySolarPhysicalConfig"
PhysicalConfig.ContractVersion = "0.1"

PhysicalConfig.Ownership = table.freeze({
	physicalConfigurationFields = "Roblox Simulator",
	financialModelParameters = "Python/Streamlit Solar Investment Calculator",
	note = "Roblox manages physical/visual configuration only; financial-model parameters are not part of this contract.",
})

PhysicalConfig.Classifications = table.freeze({
	Approved = "Approved",
	Provisional = "Provisional",
	Deferred = "Deferred",
	RequiresTesting = "Requires testing",
})

local farmLayouts = table.freeze({
	"rectangular",
	"land_fitted",
	"custom",
})

PhysicalConfig.FarmLayouts = farmLayouts

local defaults = table.freeze({
	panel_count = 500000,
	panel_rating_wp = 550,
	land_area_ha = 400,
	array_spacing_m = 5.0,
	panel_azimuth_deg = 180,
	panel_tilt_deg = 15,
	farm_layout = "rectangular",
})

PhysicalConfig.Defaults = defaults

PhysicalConfig.Fields = table.freeze({
	panel_count = table.freeze({
		label = "Panel count",
		valueType = "integer",
		unit = "panels",
		default = defaults.panel_count,
		owner = "Roblox Simulator",
		classification = PhysicalConfig.Classifications.Provisional,
	}),
	panel_rating_wp = table.freeze({
		label = "Panel rating",
		valueType = "number",
		unit = "Wp",
		default = defaults.panel_rating_wp,
		owner = "Roblox Simulator",
		classification = PhysicalConfig.Classifications.Provisional,
		acceptedRange = table.freeze({ min = 100, max = 1000 }),
		acceptedRangeClassification = PhysicalConfig.Classifications.Approved,
		validationClassification = PhysicalConfig.Classifications.Provisional,
	}),
	land_area_ha = table.freeze({
		label = "Land area",
		valueType = "number",
		unit = "ha",
		default = defaults.land_area_ha,
		owner = "Roblox Simulator",
		classification = PhysicalConfig.Classifications.Provisional,
	}),
	array_spacing_m = table.freeze({
		label = "Array spacing",
		valueType = "number",
		unit = "m",
		default = defaults.array_spacing_m,
		owner = "Roblox Simulator",
		classification = PhysicalConfig.Classifications.Provisional,
		acceptedRange = table.freeze({ min = 1.0, max = 20.0 }),
		acceptedRangeClassification = PhysicalConfig.Classifications.Approved,
		validationClassification = PhysicalConfig.Classifications.Provisional,
	}),
	panel_azimuth_deg = table.freeze({
		label = "Panel azimuth",
		valueType = "integer",
		unit = "deg",
		default = defaults.panel_azimuth_deg,
		owner = "Roblox Simulator",
		classification = PhysicalConfig.Classifications.Provisional,
	}),
	panel_tilt_deg = table.freeze({
		label = "Panel tilt",
		valueType = "integer",
		unit = "deg",
		default = defaults.panel_tilt_deg,
		owner = "Roblox Simulator",
		classification = PhysicalConfig.Classifications.Provisional,
	}),
	farm_layout = table.freeze({
		label = "Farm layout",
		valueType = "string",
		unit = "enum",
		default = defaults.farm_layout,
		owner = "Roblox Simulator",
		classification = PhysicalConfig.Classifications.Approved,
		validationClassification = PhysicalConfig.Classifications.Provisional,
		allowedValues = farmLayouts,
	}),
})

PhysicalConfig.FieldOrder = table.freeze({
	"panel_count",
	"panel_rating_wp",
	"land_area_ha",
	"array_spacing_m",
	"panel_azimuth_deg",
	"panel_tilt_deg",
	"farm_layout",
})

return table.freeze(PhysicalConfig)
