class Point: 
	var locked: bool
	var position: Vector3
	var previous_position: Vector3
	
	func _init(position: Vector3, locked: bool = false) -> void:
		self.position = position
		self.previous_position = position
		self.locked = locked

class Constraint:
	var point_a: Point
	var point_b: Point
	var length: float
	
	func _init(point_a: Point, point_b: Point) -> void:
		self.point_a = point_a
		self.point_b = point_b
		length = point_a.position.distance_to(point_b.position)

enum Property {
	SEGMENTS = 0,
	ITERATIONS = 1,
	RADIUS = 2,
	MASS = 3,
	GRAVITY_SCALE = 4,
	DAMPENING = 5,
	WIND_ENABLED = 6,
	WIND_FORCE = 7,
	WIND_DIRECTION = 8,
	WIND_TURBULANCE_STRENGTH = 9,
	WIND_TURBULANCE_SMOOTHING = 10,
	FROM = 11,
	TO = 12,
	ANCHOR_START = 13,
	ANCHOR_STOP = 14,
	COLLISION_MASK = 15
}

class Simulation:
	var points: Array[Point]:
		get:
			return _points

	var _segments: int = 6
	var _iterations: int = 16
	var _radius: float = 0.1
	var _dampening: float = 0.1
	var _wind_enabled: bool = false
	var _wind_force: float = 0
	var _wind_direction: Vector3 = Vector3.ZERO
	var _wind_turbulance_strength: float = 0
	var _wind_turbulance_smoothing: float = 1
	var _mass: float = 1
	var _gravity_scale: float = 1.0
	var _from: Vector3 = Vector3.ZERO
	var _to: Vector3 = Vector3.DOWN
	var _anchor_start: bool = true
	var _anchor_stop: bool = true
	var _collision_mask: int = 0
	var _origin: Vector3 = Vector3.ZERO

	var _simulation_time: float
	var _previous_fluctation: float
	var _points: Array[Point] = []
	var _constraints: Array[Constraint]

	func apply_impulse(force: Vector3, offset: Vector3) -> void:
		pass

	func update(delta: float) -> void:
		
		_simulation_time += delta
		
		# update joints
		for i in len(_points):
			var point: Point = _points[i]
			if point.locked:
				# Todo: move with global position
				pass
			else:
				
				# Todo: Better outline integration formula
				
				# p(t +1) = 2p(t)− p(t −1) +a∆t
				var previous_position: Vector3 = point.position
				
				var position_delta: Vector3 = point.position - point.previous_position
				var dampen_factor: float = 1.0 - _dampening
				var gravitational_acceleration: Vector3 = _gravity_scale * _mass * delta**2 * Vector3.DOWN
				
				# Todo: move to math utils?
				 # Calculate the exponential decay factor based on the turbulence timescale
				var decay_factor: float = exp(-delta/_wind_turbulance_smoothing)
				
				# Update the fluctuation component using an autoregressive model
				var fluctuation: float = _previous_fluctation * decay_factor + _wind_turbulance_strength * _wind_force * sqrt(1 - decay_factor * decay_factor) * (randf() * 2 - 1)

				#var fluctuation: float = _previous_fluctuaction \
					#* exp(-delta / _wind_turbulance_speed) \
					#+ _wind_turbulance_strength * _wind_force \
					#* sqrt(1 - exp(-2 * delta / _wind_turbulance_speed)) * randf()
				# Total wind velocity
				var wind_velocity: Vector3 = ((_wind_force - fluctuation) * _wind_direction * delta) if _wind_enabled else Vector3.ZERO

				# Store the current fluctuation for the next step
				_previous_fluctation = fluctuation
				
				#var x: float = _simulation_time + (i * len(_points) * delta)
				#var tubulance_value = (0.5 * sin(x) +
				#0.3 * sin(2 * x) +
				 #0.2 * sin(3 * x) +
				#0.1 * sin(5 * x))
				#var wind_turbulance: Vector3 = _wind_force * _wind_turbulance * (tubulance_value + 1) /1.5
				#var wind: Vector3 = (_wind_force - wind_turbulance) * delta # todo turbulance
				var velocity: Vector3 =  (position_delta - wind_velocity) * dampen_factor + gravitational_acceleration
				
				# Todo: Add other external forces
				
				# Todo: dampening formula
				
				# Todo: Check collisions - shapecasting? 
				# Todo: Zero-out velocities in collision vector
					
				point.position += velocity
				
				point.previous_position = previous_position
		
		# update segments (constraints)
		for discard in _iterations: # Todo: if ignored values is full, don't do (need to see if this is more performant)
			for i in len(_constraints):
				# Todo: if constraint delta is less than epsilon, ignore on each iteration
				
				var constraint: Constraint = _constraints[i]
				
				# Todo: see how this can be simplified
				var positional_delta: Vector3 = constraint.point_b.position - constraint.point_a.position
				var distance: float = constraint.point_a.position.distance_to(constraint.point_b.position)
				var difference: float = constraint.length - distance
				var perecent: float = difference / distance / 2
				var positional_offset: Vector3 = positional_delta * perecent
				
				# Todo: Zero-out velocities in collision vector
				if not constraint.point_a.locked:
					constraint.point_a.position -= positional_offset
				if not constraint.point_b.locked:
					constraint.point_b.position += positional_offset

	func init() -> void:
		
		var start_point: Point = Point.new(_from, _anchor_start)
		var stop_point: Point = Point.new(_to, _anchor_stop)
		
		_constraints = []
		_points = [start_point]
		var previous_point: Point = start_point
		var previous_position: Vector3 = start_point.position
		for i in _segments - 1:
			var interpolation_factor: float = 1.0 / (_segments - i)
			var interpolated_position: Vector3 = previous_position.lerp(stop_point.position, interpolation_factor)
			previous_position = interpolated_position
			
			var point: Point = Point.new(interpolated_position)
			_points.append(point)
			
			var constraint: Constraint = Constraint.new(previous_point, point)
			_constraints.append(constraint)
			previous_point = point
		
		_constraints.append(Constraint.new(_points[-1], stop_point))
		_points.append(stop_point)

	func set_properties(properties: Dictionary) -> void:
		for property: Property in properties:
			match property:
				Property.SEGMENTS:
					_segments = properties[property]
				Property.ITERATIONS:
					_iterations = properties[property]
				Property.RADIUS:
					_radius = properties[property]
				Property.MASS:
					_mass = properties[property]
				Property.GRAVITY_SCALE:
					_gravity_scale = properties[property]
				Property.DAMPENING:
					_dampening = properties[property] / 100
				Property.WIND_ENABLED:
					_wind_enabled = properties[property]
				Property.WIND_FORCE:
					_wind_force = properties[property]
				Property.WIND_DIRECTION:
					_wind_direction = Vector3(properties[property]).normalized()
				Property.WIND_TURBULANCE_STRENGTH:
					_wind_turbulance_strength = properties[property]
				Property.WIND_TURBULANCE_SMOOTHING:
					_wind_turbulance_smoothing = properties[property] * 100
				Property.FROM:
					_from = properties[property]
				Property.TO:
					_to = properties[property]
				Property.ANCHOR_START:
					_anchor_start = properties[property]
					if len(_points) > 0:
						_points[0].locked = self._anchor_start
				Property.ANCHOR_STOP:
					_anchor_stop = properties[property]
					if len(_points) > 1:
						_points[-1].locked = self._anchor_stop
				Property.COLLISION_MASK:
					_collision_mask = properties[property]

	func _init(properties: Dictionary) -> void:
		set_properties(properties)
		init()
