-- TUTA DA GINNASTICA (stella Q, buff): piu' veloce e piu' saltellante come sempre. In piu' accanto al nemico
-- atterra una TUTA gigante vuota, giacca e pantaloni a righe, che fa riscaldamento: "SALTELLI! UNO! DUE!".
-- Ogni volta che ricade apre braccia e gambe e il suolo trema (il cerchio avvisa a ogni salto). Poi
-- "E ORA... UNA FLESSIONE!": si stende di colpo a terra proprio sopra di lui, "PUF!", e si rialza: "FATTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 80, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local c1 = item.colors[1] or BLUE
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = P + side * 3 * sz
		local L = 3.1
		local parts = {}
		local function mk(size, color)
			local p = S.part({ size = size * sz, color = color, mat = "Fabric", life = L })
			parts[#parts + 1] = p
			return p
		end
		local jacket = mk(Vector3.new(3, 3.2, 1.6), c1)
		local zip = mk(Vector3.new(0.2, 3.2, 1.7), c2)
		local arms, legs, stripes = {}, {}, {}
		for i = 1, 2 do
			arms[i] = mk(Vector3.new(0.9, 3, 0.9), c1)
			legs[i] = mk(Vector3.new(1.2, 3.4, 1.2), c1)
			stripes[i] = mk(Vector3.new(1.25, 3.4, 0.3), c2)
		end
		-- la tuta guarda verso il nemico; lie = 0 in piedi, 1 stesa a terra sopra di lui
		local st = { y = 18, open = 0, lie = 0 }
		local F = CFrame.lookAt(C, C - side)
		S.loop(function()
			if not jacket.Parent then
				return false
			end
			local pos = C:Lerp(P, st.lie)
			local base = CFrame.new(pos + UP * st.y) * (F - F.Position) * CFrame.Angles(-1.5 * st.lie, 0, 0)
			local hip = base * CFrame.new(0, (3.4 - 2.6 * st.lie) * sz, 0)
			jacket.CFrame = hip * CFrame.new(0, 1.6 * sz, 0)
			zip.CFrame = hip * CFrame.new(0, 1.6 * sz, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				arms[i].CFrame = hip * CFrame.new(s * 1.6 * sz, 3 * sz, 0) * CFrame.Angles(0, 0, s * (0.2 + 2.6 * st.open)) * CFrame.new(0, -1.5 * sz, 0)
				local lg = hip * CFrame.new(s * 0.7 * sz, 0, 0) * CFrame.Angles(0, 0, s * 0.5 * st.open) * CFrame.new(0, -1.7 * sz, 0)
				legs[i].CFrame = lg
				stripes[i].CFrame = lg * CFrame.new(s * 0.05, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.warn(C, 5, 1.0, c)
		S.anim(0.5, function(a)
			st.y = 18 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = C, r = 3 })
			S.say(jacket, "SALTELLI!", c2, 0.6)
		end)
		local function jack(t0, word, dmg)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.anim(0.45, function(a)
					st.y = 3 * 4 * a * (1 - a)
					st.open = math.sin(a * math.pi)
				end, function()
					if not u.alive then
						return
					end
					st.open = 0
					S.show("label", C + UP * 8, { tx = word, c = c2, size = 1.1 })
					S.fx("quake", { pos = C, r = 5 })
					S.hit(u, C, 5, dmg * k, { knock = 10, up = 10, fx = item.fx, bag = bag })
				end)
			end, "tuta saltello")
		end
		jack(0.55, "UNO!", 3)
		G.after(1.0, function()
			S.warn(C, 5, 0.55, c)
		end, "tuta avviso")
		jack(1.1, "DUE!", 3)
		G.after(1.5, function()
			if not (u.alive and jacket.Parent) then
				return
			end
			S.say(jacket, "E ORA... UNA FLESSIONE!", c2, 0.9)
			S.warn(P, 4.5, 0.75, c)
			G.after(0.45, function()
				S.anim(0.3, function(a)
					st.lie = a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PUF!", c = c1, size = 1.3 })
					S.fx("poof", { c = c1, pos = P + UP, r = 4 })
					local nn = S.hit(u, P, 4.5, 9 * k, { knock = 22, stun = 0.6, fx = item.fx, bag = bag }); print("DBGTUTA", nn, e.alive and (G.pos(e) - P).Magnitude)
					G.after(0.35, function()
						S.anim(0.3, function(a)
							st.lie = 1 - a
						end, function()
							S.say(jacket, "FATTO!", c2, 0.6)
							for i = 1, #parts do
								if parts[i].Parent then
									S.fade(parts[i], 0.35)
								end
							end
						end)
					end, "tuta su")
				end)
			end, "tuta flessione")
		end, "tuta flessione avviso")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "tuta_da_ginnastica")
		end,
	}
end
