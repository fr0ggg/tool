-- SPETTRO DI BROCKEN (stella P, summon): la tua ombra gigante nella nebbia arriva come sempre, con il suo
-- ALONE arcobaleno che le gira attorno alla testa. Ogni tanto pero' vuole giocare a PESTA L'OMBRA: l'ombra
-- del nemico si allunga nera per terra e trema, "TI PESTO L'OMBRA!". Il gigante alza il piedone e sopra
-- l'ombra cala un'enorme suola di nebbia (il cerchio e' l'avviso)... "STAMP!": l'ombra resta inchiodata al
-- pavimento e il nemico con lei, fermo come una statua, mentre l'alone fa un giro di festa. "PRESA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOG = Color3.fromRGB(150, 155, 170)
	local SHADOW = Color3.fromRGB(20, 20, 30)
	local RAINBOW = {
		Color3.fromRGB(255, 80, 80),
		Color3.fromRGB(255, 170, 60),
		Color3.fromRGB(255, 240, 80),
		Color3.fromRGB(90, 220, 110),
		Color3.fromRGB(80, 160, 255),
		Color3.fromRGB(170, 100, 255),
	}

	local function stomp(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or FOG)
		local P = S.ground(G.pos(t))
		local away = G.flatDir(G.pos(me), P)
		if away.Magnitude < 0.1 then
			away = Vector3.new(0, 0, 1)
		end
		local L = 2.8
		S.hold(me, 2.2)
		rec.haloFast = G.now() + 2.4
		S.say(me.model, "TI PESTO L'OMBRA!", c, 0.8)
		local shade = S.part({ size = Vector3.new(2.4, 0.1, 2.5), color = SHADOW, transp = 0.25, life = L })
		local sole = S.part({ size = Vector3.new(4.2, 1.2, 6.5), color = c, transp = 0.35, life = L })
		local toes = {}
		for i = 1, 3 do
			toes[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.2, 1.5), color = c, transp = 0.35, life = L })
		end
		-- len = ombra allungata, y = altezza della suola, pinned = ombra inchiodata
		local st = { len = 2.5, y = 16, pinned = false }
		S.loop(function(dt, tt)
			if not shade.Parent then
				return false
			end
			local tp = (t.alive and not st.pinned) and S.ground(G.pos(t)) or P
			local jit = st.pinned and 0 or math.sin(tt * 30) * 0.15
			local mid = tp + away * (st.len / 2) + UP * 0.08
			shade.Size = Vector3.new(2.4, 0.1, st.len)
			shade.CFrame = CFrame.lookAt(mid, mid + away) * CFrame.new(jit, 0, 0)
			local fc = CFrame.lookAt(P + UP * (0.6 + st.y), P + UP * (0.6 + st.y) + away)
			sole.CFrame = fc
			for i = 1, 3 do
				toes[i].CFrame = fc * CFrame.new((i - 2) * 1.3, 0.1, -3.4)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.5, function(a)
			st.len = 2.5 + 6 * S.ease.out(a)
		end)
		if me.model then
			S.pose(me.model, "LegR", CFrame.Angles(math.rad(-75), 0, 0), 0.5)
			S.pose(me.model, "ArmL", CFrame.Angles(0, 0, math.rad(40)), 0.4)
		end
		S.anim(0.6, function(a)
			st.y = 16 - 8 * S.ease.out(a)
		end)
		S.seq({
			{ 0.5, function()
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.1, function(a)
					st.y = 8 * (1 - a)
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					st.pinned = true
					if me.model then
						S.pose(me.model, "LegR", CFrame.new(), 0.15)
					end
					S.show("label", P + UP * 6, { tx = "STAMP!", c = c, size = 1.4 })
					S.shake(P, 0.9)
					S.fx("thud", { pos = P, r = 4 })
					S.show("rainbow", P + UP * 2, { c = RAINBOW[1], c2 = RAINBOW[5], r = 5 })
					S.hit(me, P, 4.5, 8 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
				end)
			end },
			{ 1.7, function()
				S.anim(0.4, function(a)
					st.y = 9 * a
				end)
				S.say(P + UP * 7, "PRESA!", RAINBOW[3], 0.6)
				if me.model then
					S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				end
			end },
			{ 2.3, function()
				S.fade(sole, 0.3)
				S.fade(shade, 0.4)
				for i = 1, 3 do
					S.fade(toes[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			local L = 14
			local halo = {}
			for i = 1, 6 do
				halo[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = RAINBOW[i], neon = true, transp = 0.2, life = L })
			end
			local spin = 0
			S.loop(function(dt, t)
				if not (u.alive and S.alive(rec) and halo[1].Parent) then
					for i = 1, 6 do
						if halo[i].Parent then
							S.fade(halo[i], 0.3)
						end
					end
					return false
				end
				local fast = G.now() < (rec.haloFast or 0)
				spin = spin + dt * (fast and 7 or 1.2)
				local h = u.height or 12
				local top = (u.pos or G.pos(u)) + UP * (h * 0.92)
				local R = math.max(1.6, h * 0.16)
				for i = 1, 6 do
					local a = spin + i * math.pi / 3
					halo[i].CFrame = CFrame.new(top + Vector3.new(math.cos(a) * R, math.sin(a) * R * 0.25 + (fast and math.sin(t * 9 + i) * 0.4 or 0), math.sin(a) * R))
				end
				return true
			end, L)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.2,
				fn = function(me, t)
					return stomp(me, t, rec)
				end,
			}
		end,
	}
end
