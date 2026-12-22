
## The spring-damper formula used to calculate torque wherein..
## F = kx - cv
## 
## param k: spring stiffness
## param x: displacement from rest
## param c: dampenging coefficient
## param v: velocity
## return: the calculated torque
static func spring_damper(k: float, x: float, c: float, v: float) -> float:
	return k*x - c*v
