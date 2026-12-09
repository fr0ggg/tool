-- RETINO ACCHIAPPAINSETTI (stella N, melee): lo swish che impiglia il nemico resta. Al primo colpo e poi
-- ogni quattro un retino gigante si alza sopra di lui (il cerchio e' l'avviso) e "SWISH!" cala giu': PRESO
-- come una farfalla! Spunta una lente d'ingrandimento che lo osserva, "OOH... ESEMPLARE RARO!", e gli
-- appende il cartellino "N. 001". Poi, da bravo naturalista, lo lascia andare con gentilezza: il retino si
-- capovolge, "VOLA VIA, PICCOLINO!", e il nemico viene lanciato in aria tra le farfalline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NET = Color3.fromRGB(245, 245, 240)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function catch(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.retinoT = G.now() + 2.8
		local k = S.mul(item)
		local cN = item.colors[1] or NET
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 220, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local R = 3.2
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2 * R + 0.4, 2 * R + 0.4), color = cW, life = L })
		local mesh = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2 * R, 2 * R), color = cN, mat = "Fabric", transp = 0.45, life = L })
		local sack = S.part({ shape = "Ball", size = Vector3.new(2 * R, 2 * R, 2 * R), color = cN, mat = "Fabric", transp = 0.6, life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = cW, mat = "Wood", life = L })
		-- st.y = altezza della bocca del retino, st.tilt = 0 bocca in giu', pi = capovolto
		local st = { y = 10, tilt = 0 }
		S.loop(function(dt, t)
			if not rim.Parent then
				return false
			end
			local cf = S.face(P + UP * st.y, d) * CFrame.Angles(st.tilt, 0, 0)
			rim.CFrame = cf * VERT
			mesh.CFrame = cf * CFrame.new(0, 0.1, 0) * VERT
			sack.CFrame = cf * CFrame.new(0, R * 0.8, 0)
			stick.CFrame = cf * CFrame.new(0, 0, R + 4.4) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, L)
		S.warn(P, R, 0.7, c)
		S.show("label", P + UP * 12, { tx = "SWISH...", c = cN, size = 0.8 })
		G.after(0.55, function()
			S.anim(0.15, function(a)
				st.y = 10 - 9.6 * a * a
			end, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "PRESO!", cW, 0.6)
				S.hit(u, P, R, 5 * k, { knock = 0, stun = 1, slow = 1.5, fx = item.fx, bag = w })
			end)
		end, "retino giu")
		-- la lente d'ingrandimento e il cartellino
		local spot = P + side * 4 + UP * 4
		local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.4, 2.4), color = GLASS, mat = "Glass", transp = 0.35, life = 2, cf = CFrame.lookAt(spot, P + UP * 2) * CFrame.Angles(0, math.pi / 2, 0) })
		lens.Transparency = 1
		local tag = S.part({ size = Vector3.new(1.2, 0.8, 0.1), color = Color3.fromRGB(255, 250, 230), life = 2, cf = CFrame.new(P + UP * 0.5 - d * (R + 0.2)) })
		tag.Transparency = 1
		G.after(0.85, function()
			if not (u.alive and lens.Parent) then
				return
			end
			lens.Transparency = 0.35
			S.anim(0.5, function(a)
				lens.CFrame = CFrame.lookAt(spot + d * math.sin(a * math.pi * 2) * 1.2, P + UP * 2) * CFrame.Angles(0, math.pi / 2, 0)
			end)
			S.say(spot + UP * 2, "OOH... ESEMPLARE RARO!", c, 0.8)
			tag.Transparency = 0
			S.show("label", tag.Position + UP * 1.5, { tx = "N. 001", c = cW, size = 0.6 })
		end, "retino lente")
		G.after(1.35, function()
			if u.alive then
				S.warn(P, R + 0.5, 0.6, c)
			end
		end, "retino avviso")
		G.after(1.95, function()
			S.fade(lens, 0.2)
			S.fade(tag, 0.2)
			if not u.alive then
				return
			end
			S.say(P + UP * 8, "VOLA VIA, PICCOLINO!", cN, 0.8)
			S.anim(0.4, function(a)
				st.y = 0.4 + 5 * a
				st.tilt = math.pi * a
			end)
			S.hit(u, P, R + 0.5, 3 * k, { knock = 10, up = 22, fx = item.fx, bag = w })
			S.show("confetti", P + UP * 3, { c = cN, c2 = c, n = 12 })
			S.show("glyphs", P + UP * 2, { tx = "~", c = c, n = 6, mode = "rise" })
		end, "retino libera")
		G.after(2.45, function()
			S.fade(rim, 0.3)
			S.fade(mesh, 0.3)
			S.fade(sack, 0.3)
			S.fade(stick, 0.3)
		end, "retino fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.retinoT or 0) then
				return
			end
			catch(ps, item, w)
		end,
	}
end
