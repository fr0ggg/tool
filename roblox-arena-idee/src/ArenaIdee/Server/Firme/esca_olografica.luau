-- ESCA OLOGRAFICA (stella L, summon): la tua copia di luce che si prende i colpi resta. In piu' ogni
-- tanto la copia alza un raggio azzurro e proietta sopra il nemico un PACCO REGALO luminoso che gira e
-- scende piano: "BONUS GRATIS!" (il cerchio a terra e' l'avviso). Quando arriva giu' sfarfalla, "ERA
-- FINTO!", e si sfa in tre anelli di luce che lo stringono e lo pizzicano: "BZZT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function bait(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or CYAN
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(target))
		local L = 2.9
		S.hold(me, 2.4)
		local src = G.pos(me) + UP * 3
		local beam = S.part({ size = Vector3.new(0.3, 0.3, 1), color = cC, neon = true, transp = 0.4, life = 1.4 })
		local box = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = GOLD, neon = true, transp = 0.35, life = L })
		local rib1 = S.part({ size = Vector3.new(2.5, 2.5, 0.5), color = cC, neon = true, transp = 0.25, life = L })
		local rib2 = S.part({ size = Vector3.new(0.5, 2.5, 2.5), color = cC, neon = true, transp = 0.25, life = L })
		local st = { y = 8, ang = 0, flick = false }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			st.ang = st.ang + dt * 3
			local cf = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.ang, 0)
			local tr = (st.flick and math.floor(t * 20) % 2 == 0) and 0.9 or 0.35
			box.CFrame = cf
			box.Transparency = tr
			rib1.CFrame = cf
			rib2.CFrame = cf
			if beam.Parent then
				local top = P + UP * st.y
				beam.Size = Vector3.new(0.3, 0.3, (top - src).Magnitude)
				beam.CFrame = CFrame.lookAt((src + top) / 2, top)
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "BONUS GRATIS!", GOLD, 0.9)
		S.warn(P, 4, 1.3, c)
		S.anim(1.2, function(a)
			st.y = 8 - 5.5 * a
		end)
		S.seq({
			{ 1.0, function()
				st.flick = true
				S.fade(beam, 0.2)
			end },
			{ 1.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "ERA FINTO!", c = cC, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "01", c = cC, mode = "burst", n = 10 })
				for _, p in ipairs({ box, rib1, rib2 }) do
					S.fade(p, 0.15)
				end
				S.hit(u, P, 4, 5 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
				local rings = {}
				for i = 1, 3 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 9, 9), color = cC, neon = true, transp = 0.3, life = 1.2 })
				end
				S.warn(P, 3, 0.6, c)
				S.anim(0.6, function(a)
					for i = 1, 3 do
						local d = 9 - 6.5 * a
						rings[i].Size = Vector3.new(0.25, d, d)
						rings[i].CFrame = CFrame.new(P + UP * (i * 1.4 + math.sin(a * 9 + i) * 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					if S.alive(rec) and u.alive then
						S.show("label", P + UP * 6, { tx = "BZZT!", c = GOLD, size = 1.3 })
						S.show("sparkle", P + UP * 2, { c = cC, n = 10 })
						S.hit(u, P, 3.2, 7 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
					end
					for i = 1, 3 do
						S.fade(rings[i], 0.2)
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.eoN = (rec.eoN or 0) + 1
			if rec.eoN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 40,
				pause = 2.4,
				next = G.now() + 0.5,
				fn = function(me, t)
					return bait(me, t, rec)
				end,
			}
		end,
	}
end
