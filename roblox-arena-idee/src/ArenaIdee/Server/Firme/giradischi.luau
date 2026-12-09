-- GIRADISCHI (stella H, force): il vortice che fa girare i nemici resta. Al primo colpo e poi ogni quattro,
-- sotto il nemico si posa un DISCO gigante che gira (e' il cerchio d'avviso) e di lato arriva il braccio
-- con la puntina. "SKRATCH!": il disco va avanti e indietro tre volte e sballotta chi ci sta sopra; poi
-- la puntina salta, il disco si spacca in sei spicchi che schizzano via: "DISCO ROTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local GROOVE = Color3.fromRGB(55, 55, 65)
	local LABEL = Color3.fromRGB(60, 160, 255)
	local ARM = Color3.fromRGB(195, 195, 205)
	local FLAT = CFrame.Angles(0, 0, math.rad(90))

	local function scratch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or LABEL)
		local R = 6 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.2, 0.2), color = item.colors[1] or BLACK, mat = "Glass", life = 3.2 })
		local groove = S.part({ shape = "Cylinder", size = Vector3.new(0.32, 0.2, 0.2), color = GROOVE, life = 3.2 })
		local lab = S.part({ shape = "Cylinder", size = Vector3.new(0.36, 0.2, 0.2), color = c, neon = true, life = 3.2 })
		local stripe = S.part({ size = Vector3.new(0.2, 0.38, 0.4), color = Color3.new(1, 1, 1), life = 3.2 })
		local post = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.2, 1.2), color = ARM, mat = "Metal", life = 3.2,
			cf = CFrame.new(P + side * (R + 2) + UP * 1.5) * FLAT })
		local arm = S.part({ size = Vector3.new(0.35, 0.35, R + 1), color = ARM, mat = "Metal", life = 3.2 })
		local st = { ang = 0, spd = 5, r = 0, swing = 0, lift = 1.5 }
		local pivot = P + side * (R + 2) + UP * 3
		S.loop(function(dt)
			if not disc.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local base = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, st.ang, 0)
			disc.Size = Vector3.new(0.3, st.r * 2, st.r * 2)
			groove.Size = Vector3.new(0.32, st.r * 1.6, st.r * 1.6)
			lab.Size = Vector3.new(0.36, st.r * 0.7, st.r * 0.7)
			disc.CFrame = base * FLAT
			groove.CFrame = disc.CFrame
			lab.CFrame = disc.CFrame
			stripe.CFrame = base * CFrame.new(0, 0.05, st.r * 0.22)
			-- il braccio gira dal parcheggio fin sopra il bordo del disco, poi la puntina scende
			local dirA = (-side * math.cos(st.swing) + d * math.sin(st.swing) * 0.4).Unit
			local tip = pivot + dirA * (R + 1) - UP * st.lift
			arm.CFrame = CFrame.lookAt((pivot + tip) / 2, tip)
			return true
		end, 3.2)
		S.anim(0.4, function(a)
			st.r = R * S.ease.back(a)
		end)
		st.swing = -0.9
		S.anim(0.8, function(a)
			st.swing = -0.9 + 0.9 * S.ease.out(a)
			st.lift = 1.5 + 1.4 * a
		end)
		S.warn(P, R, 1, c)
		S.say(u.model, "SU IL VOLUME!", c, 0.9)
		S.show("glyphs", P + UP * 3, { tx = "♪♫", c = c, n = 6, mode = "swirl", dur = 1 })
		local function scr(i)
			if not (u.alive and disc.Parent) then
				return
			end
			local sign = (i % 2 == 1) and -1 or 1
			st.spd = 18 * sign
			S.show("label", P + UP * 5, { tx = (i == 1) and "SKRATCH!" or "ZIGA!", c = c, size = 0.9 + i * 0.15 })
			local _, list = S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = w })
			for j = 1, #(list or {}) do
				local v = list[j].u
				if v.alive then
					local rad = G.flatDir(P, G.pos(v))
					G.knock(v, Vector3.new(-rad.Z, 0, rad.X) * (26 * sign) + UP * 6)
				end
			end
		end
		S.seq({
			{ 1, function() scr(1) end },
			{ 1.35, function() scr(2) end },
			{ 1.7, function()
				scr(3)
				if disc.Parent then
					-- la puntina salta: avviso del finale
					S.warn(P, R + 1, 0.65, c)
					S.anim(0.3, function(a)
						st.lift = 2.9 - 2.5 * a
						st.swing = a * 0.5
					end)
				end
			end },
			{ 2.35, function()
				if not (u.alive and disc.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "DISCO ROTTO!", c = c, size = 1.3 })
				S.shake(P, 1)
				for i = 1, 6 do
					local a = i * math.pi / 3 + st.ang
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local wedge = S.part({ size = Vector3.new(R * 0.9, 0.3, R * 0.9), color = item.colors[1] or BLACK, mat = "Glass", life = 1,
						cf = S.face(P + out * R * 0.45 + UP * 0.3, out) })
					S.fly(wedge, wedge.Position, P + out * (R + 9) + UP * 0.5, 0.6, 4)
					S.fade(wedge, 0.9)
				end
				S.hit(u, P, R + 1, 7 * k, { knock = 35, up = 20, fx = item.fx, bag = w })
				S.remove(disc)
				S.remove(groove)
				S.remove(lab)
				S.remove(stripe)
				S.fade(arm, 0.4)
				S.fade(post, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			scratch(ps, item, w)
		end,
	}
end
