--!strict

local Theme = {
	Background = Color3.fromRGB(10, 18, 26),
	Surface = Color3.fromRGB(20, 33, 45),
	SurfaceMuted = Color3.fromRGB(30, 47, 62),
	SurfaceRaised = Color3.fromRGB(38, 58, 76),
	Accent = Color3.fromRGB(245, 184, 65),
	AccentText = Color3.fromRGB(18, 24, 30),
	TextPrimary = Color3.fromRGB(236, 243, 248),
	TextSecondary = Color3.fromRGB(164, 184, 199),
	Border = Color3.fromRGB(55, 80, 100),
	FontRegular = Enum.Font.Gotham,
	FontBold = Enum.Font.GothamBold,
}

return table.freeze(Theme)
