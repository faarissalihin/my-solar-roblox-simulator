--!strict

local CameraController = {}

export type CameraControllerState = {
	target: Vector3,
	azimuth: number,
	elevation: number,
	distance: number,
	minDistance: number,
	maxDistance: number,
}

function CameraController.new(initialTarget: Vector3, initialDistance: number): any
	local state: CameraControllerState = {
		target = initialTarget,
		azimuth = math.rad(45),
		elevation = math.rad(35),
		distance = math.max(initialDistance, 1),
		minDistance = 2,
		maxDistance = 100000,
	}

	local controller: any = {}

	function controller.apply(camera: Camera): ()
		local horizontal = math.cos(state.elevation) * state.distance
		local offset = Vector3.new(
			math.sin(state.azimuth) * horizontal,
			math.sin(state.elevation) * state.distance,
			math.cos(state.azimuth) * horizontal
		)
		camera.CFrame = CFrame.lookAt(state.target + offset, state.target)
	end

	function controller.orbit(deltaAzimuth: number): ()
		state.azimuth += deltaAzimuth
	end

	function controller.zoom(factor: number): ()
		local newDistance = state.distance * factor
		state.distance = math.min(state.maxDistance, math.max(state.minDistance, newDistance))
	end

	function controller.reset(newTarget: Vector3, newDistance: number): ()
		state.target = newTarget
		state.azimuth = math.rad(45)
		state.elevation = math.rad(35)
		state.distance = math.min(state.maxDistance, math.max(state.minDistance, newDistance))
	end

	function controller.getDistance(): number
		return state.distance
	end

	function controller.getAzimuth(): number
		return state.azimuth
	end

	function controller.getElevation(): number
		return state.elevation
	end

	return controller
end

return table.freeze(CameraController)
