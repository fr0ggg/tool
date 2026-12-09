-- CIAK (stella I, melee): le lavagnate che bloccano restano. Al primo colpo e poi ogni quarto "CIAK!":
-- per terra, sotto il nemico, il nastro adesivo giallo segna una X ("AL SEGNO!") e dall'alto cala la
-- trave del set con un grosso riflettore che lo inquadra con il suo fascio di luce. Il riflettore
-- traballa, "CRIC... OPS!", e gli cade in testa: "CRASH!". Tu applaudi: "STOP! PERFETTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TAPE = Color3.fromRGB(255, 220, 40)
	local IRON = Color3.fromRGB(45, 45, 50)
	local LIGHT = Color3.fromRGB(255, 245, 200)

	local function accident(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LIGHT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Y = 12
		S.show("label", u.model, { tx = "CIAK!", c = Color3.new(1, 1, 1), size = 0.9 })
		-- la X di nastro adesivo
		for s = -1, 1, 2 do
			S.part({ size = Vector3.new(0.5, 0.06, 4.5), color = TAPE, life = 1.8,
				cf = S.face(P + UP * 0.05, d) * CFrame.Angles(0, s * math.pi / 4, 0) })
		end
		S.say(u.model, "AL SEGNO!", TAPE, 0.6)
		S.warn(P, 3.2, 1.1, c)
		-- la trave e il riflettore che calano dall'alto
		local truss = S.part({ size = Vector3.new(0.6, 0.6, 14), color = IRON, mat = "DiamondPlate", life = 2.2 })
		local lamp = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.6, 1.6), color = IRON, mat = "Metal", life = 2.2 })
		local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.4, 1.4), color = c, neon = true, life = 2.2 })
		local beam = S.part({ shape = "Cylinder", size = Vector3.new(Y - 2, 1.2, 1.2), color = c, neon = true, transp = 0.75, life = 1.2 })
		local st = { drop = 0, wob = 0, fall = 0, t = 0 }
		S.loop(function(dt, t)
			if not lamp.Parent then
				return false
			end
			local top = P + UP * (Y + 8 * (1 - S.ease.out(math.min(1, t / 0.35))))
			truss.CFrame = S.face(top + UP * 1.2, side)
			local lp = top - UP * (st.fall * st.fall * (Y - 1)) + side * (math.sin(t * 30) * 0.15 * st.wob)
			local cf = CFrame.new(lp) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(t * 25) * 0.2 * st.wob + st.fall * 2)
			lamp.CFrame = cf
			lens.CFrame = cf * CFrame.new(-0.95, 0, 0)
			if beam.Parent then
				beam.CFrame = CFrame.new((lp + P) / 2) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, 2.2)
		S.seq({
			{ 0.4, function()
				S.show("spot", P, { c = c, dur = 0.7 })
			end },
			{ 0.6, function()
				st.wob = 1
				S.say(P + UP * (Y + 2), "CRIC... OPS!", c, 0.5)
			end },
			{ 1.1, function()
				S.remove(beam)
				S.anim(0.2, function(a)
					st.fall = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "CRASH!", c = c, size = 1.2 })
					S.show("props", P + UP, { c = c, n = 8, mode = "wedge", size = 0.4 })
					S.shake(P, 0.6)
					S.hit(u, P, 3.2, 8 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = w })
					S.fade(lamp, 0.4)
					S.fade(lens, 0.4)
				end)
			end },
			{ 1.5, function()
				S.fade(truss, 0.4)
				if u.alive then
					S.say(u.model, "STOP! PERFETTA!", Color3.new(1, 1, 1), 0.8)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.ciakBusy or 0) then
				return
			end
			w.ciakBusy = G.now() + 2.2
			accident(ps, item, w)
		end,
	}
end
