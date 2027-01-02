-- RIFLETTORE (stella K, beam): l'occhio di bue che abbaglia resta. Al primo colpo e poi ogni tre, in alto
-- accanto al nemico si accende un grosso faro da teatro e per terra si apre un cerchio di luce enorme:
-- "TUTTI GLI OCCHI SU DI TE!". Poi le lamelle del diaframma si chiudono e il cerchio si stringe sempre di
-- piu' attorno a lui (il cerchio rosso e' l'avviso), fino a un puntino accecante: "ZAC!". Buio in sala.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 245, 190)
	local BODY = Color3.fromRGB(30, 30, 35)
	local R0 = 9

	local function iris(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.irisBusy = G.now() + 3
		local k = S.mul(item)
		local cB = item.colors[1] or BODY
		local cL = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, cL)
		G.after(0.15, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 60)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local L = 2.4
			local lampPos = P + side * 7 + UP * 13
			local aimCF = CFrame.lookAt(lampPos, P)
			local lamp = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.6, 2.6), color = cB, mat = "Metal", life = L, cf = aimCF * CFrame.Angles(0, math.pi / 2, 0) })
			local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.2, 2.2), color = cL, neon = true, life = L, cf = aimCF * CFrame.new(0, 0, -1.65) * CFrame.Angles(0, math.pi / 2, 0) })
			local blades = {}
			for i = 1, 4 do
				blades[i] = S.part({ size = Vector3.new(1.3, 1.3, 0.15), color = cB, mat = "Metal", life = L })
			end
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R0 * 2, R0 * 2), color = cL, neon = true, transp = 0.55, life = L })
			local beam = S.part({ size = Vector3.new(1, 1, 1), color = cL, neon = true, transp = 0.8, life = L })
			local st = { r = R0, close = 0 }
			S.loop(function(dt, t)
				if not disc.Parent then
					return false
				end
				disc.Size = Vector3.new(0.1, st.r * 2, st.r * 2)
				disc.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				local len = (lampPos - P).Magnitude
				local wdt = math.max(0.4, st.r * 1.2)
				beam.Size = Vector3.new(wdt, wdt * 0.6, len)
				beam.CFrame = CFrame.lookAt((lampPos + P) / 2, P)
				-- le lamelle del diaframma girano verso il centro della lente
				for i = 1, 4 do
					local a = i * math.pi / 2 + st.close * 0.8
					local off = 1.5 - 0.9 * st.close
					blades[i].CFrame = aimCF * CFrame.new(0, 0, -1.8) * CFrame.Angles(0, 0, a) * CFrame.new(off, 0, 0) * CFrame.Angles(0, 0, 0.4)
				end
				return t < L
			end, L)
			S.say(lamp, "TUTTI GLI OCCHI SU DI TE!", cL, 1)
			S.warn(P, R0, 0.6, c)
			S.seq({
				{ 0.6, function()
					if not u.alive then
						return
					end
					S.show("sparkle", P + UP * 2, { c = cL, n = 8 })
					S.hit(u, P, st.r, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
				end },
				{ 0.65, function()
					S.warn(P, 3.5, 0.8, Color3.fromRGB(255, 70, 50))
					S.say(lens, "CLIC CLIC CLIC...", cB, 0.7)
					S.anim(0.8, function(a)
						st.close = a
						st.r = R0 - (R0 - 1) * S.ease.inOut(a)
					end)
				end },
				{ 1.45, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "ZAC!", c = cL, size = 1.4 })
					S.show("spot", P, { c = cL, r = 3, dur = 0.4 })
					S.show("flash", P, { c = cL, r = 14 })
					S.flash(P, cL, 4)
					S.hit(u, P, 3.5, 10 * k, { knock = 10, stun = 1, fx = item.fx, bag = w })
				end },
				{ 1.7, function()
					S.say(P + UP * 4, "BUIO IN SALA.", cB, 0.7)
					lens.Color = cB
					lens.Material = Enum.Material.Metal
					S.fade(disc, 0.2)
					S.fade(beam, 0.2)
					S.fade(lamp, 0.6)
					for i = 1, 4 do
						S.fade(blades[i], 0.6)
					end
					S.fade(lens, 0.6)
				end },
			})
		end, "riflettore")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.irisBusy or 0) then
				return
			end
			iris(ps, item, w)
		end,
	}
end
