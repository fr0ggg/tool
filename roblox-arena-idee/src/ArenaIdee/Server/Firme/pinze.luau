-- PINZA (stella J, melee): i pizzichi che bloccano restano. Al primo colpo e poi ogni quattro sopra il
-- nemico cala una PINZA gigante a manici rossi che fa "CLIC! CLAC!" a vuoto per prendere la mira (il
-- cerchio a terra). Poi lo afferra per la testa: "PRESO!", e lo gira come un bullone arrugginito,
-- "CRIC! CRIC! CRIC!", facendogli girare la testa. Alla fine da' uno strattone verso l'alto, come per
-- staccare un chiodo dal muro: "STAC!", e lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 40)
	local STEEL = Color3.fromRGB(170, 175, 185)

	local function pinch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 230, 90))
		local P = S.ground(G.pos(e))
		local st = { pos = P + UP * 14, open = 0.5, spin = 0, v = nil }
		local L = 3.4
		local jawL = S.part({ size = Vector3.new(0.6, 3, 0.6), color = cS, mat = "Metal", life = L })
		local jawR = S.part({ size = Vector3.new(0.6, 3, 0.6), color = cS, mat = "Metal", life = L })
		local hanL = S.part({ size = Vector3.new(0.8, 5, 0.8), color = cR, life = L })
		local hanR = S.part({ size = Vector3.new(0.8, 5, 0.8), color = cR, life = L })
		local pin = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cS, mat = "Metal", life = L })
		S.loop(function(dt, t)
			if not pin.Parent then
				return false
			end
			if st.v and st.v.alive and not st.free then
				st.pos = G.pos(st.v) + UP * 4.5
			end
			local base = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			local a = st.open
			pin.CFrame = base
			jawL.CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(0, -1.6, 0)
			jawR.CFrame = base * CFrame.Angles(0, 0, -a) * CFrame.new(0, -1.6, 0)
			hanL.CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(0, 2.6, 0)
			hanR.CFrame = base * CFrame.Angles(0, 0, -a) * CFrame.new(0, 2.6, 0)
			return t < L - 0.1
		end, L)
		S.warn(P, 3, 0.7, c)
		local top = P + UP * 14
		S.anim(0.5, function(a)
			st.pos = top:Lerp(P + UP * 4.5, S.ease.out(a))
			st.open = 0.5 + math.sin(a * math.pi * 3) * 0.3
		end)
		S.say(pin, "CLIC! CLAC!", cS, 0.6)
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					st.open = 0.5 * (1 - a) + 0.06
				end)
				local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = w })
				st.v = list and list[1] and list[1].u
				S.show("label", P + UP * 8, { tx = "PRESO!", c = cR, size = 1.1 })
			end },
			{ 1.0, function()
				for i = 1, 3 do
					G.after((i - 1) * 0.3, function()
						if not (st.v and st.v.alive and u.alive) then
							return
						end
						local s0 = st.spin
						S.anim(0.2, function(a)
							st.spin = s0 + a * math.pi / 2
						end)
						S.show("label", G.pos(st.v) + UP * (6 + i), { tx = "CRIC!", c = cS, size = 0.8 })
						S.hitOne(u, st.v, 2 * k, { knock = 0, fx = item.fx, bag = w })
						if i == 3 then
							S.status(st.v, "confuse", 1.4, 1, u)
						end
					end, "pinze cric")
				end
			end },
			{ 2.0, function()
				if not (st.v and st.v.alive and u.alive) then
					st.free = true
					return
				end
				st.free = true
				local p0 = st.pos
				S.anim(0.3, function(a)
					st.pos = p0 + UP * 12 * S.ease.out(a)
				end)
				S.show("label", p0 + UP * 3, { tx = "STAC!", c = c, size = 1.3 })
				S.fx("pop", { c = c, pos = p0, r = 3 })
				S.hitOne(u, st.v, 6 * k, { knock = 4, up = 28, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.anim(0.2, function(a)
					st.open = 0.06 + a * 0.6
				end)
				S.fade(jawL, 0.5)
				S.fade(jawR, 0.5)
				S.fade(hanL, 0.5)
				S.fade(hanR, 0.5)
				S.fade(pin, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			pinch(ps, item, w)
		end,
	}
end
