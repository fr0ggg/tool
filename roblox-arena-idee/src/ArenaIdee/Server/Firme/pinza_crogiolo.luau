-- PINZA DA LABORATORIO (stella O, melee): i due pizzichi con le pinze restano. Ogni cinque colpi una pinza
-- d'acciaio GIGANTE si sdraia per terra a bocca spalancata attorno al nemico (il cerchio e' l'avviso) e
-- stringe: "AHIA!". Si riapre, le punte diventano rosse e fumano, "SSSS...", e stringe ancora: "AHIA AHIA!".
-- Alla fine lo tiene stretto e lo ribalta in alto come una frittella: "E HOP!", e fa "SCOTTAVA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local HOT = Color3.fromRGB(255, 120, 40)

	local function pinch(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.pinzaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, HOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local Hg = P + d * 6 + UP * 2
		local L = 2.9
		local arms, tips = {}, {}
		for i = 1, 2 do
			arms[i] = S.part({ size = Vector3.new(0.7, 0.9, 9), color = cS, mat = "Metal", life = L })
			tips[i] = S.part({ size = Vector3.new(0.9, 1.6, 1.6), color = cS, mat = "Metal", life = L })
		end
		local pin = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.4, 1.4), color = Color3.fromRGB(60, 60, 65), mat = "Metal", life = L })
		local st = { open = 0, pitch = 0 }
		S.loop(function(dt, t)
			if not pin.Parent then
				return false
			end
			local base = CFrame.lookAt(Hg, Hg - d) * CFrame.Angles(st.pitch, 0, 0)
			pin.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local s = i == 1 and 1 or -1
				local arm = base * CFrame.Angles(0, s * (0.06 + st.open), 0)
				arms[i].CFrame = arm * CFrame.new(0, 0, -4.5)
				tips[i].CFrame = arm * CFrame.new(s * 0.6, 0, -6.6)
			end
			return u.alive
		end, L)
		local function heat(level)
			for i = 1, 2 do
				tips[i].Color = cS:Lerp(c, level)
				if level > 0.5 then
					tips[i].Material = Enum.Material.Neon
				end
			end
		end
		local function squeeze(dmg, word, up)
			S.anim(0.1, function(a)
				st.open = 0.42 * (1 - a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = word, c = c, size = 1.2 })
				S.hit(u, P, 3.2, dmg * k, { knock = 0, up = up, stun = 0.4, fx = item.fx, bag = bag })
			end)
		end
		S.anim(0.3, function(a)
			st.open = 0.42 * S.ease.back(a)
		end)
		S.say(Hg + UP * 3, "PIZZICO IN ARRIVO!", cS, 0.7)
		S.warn(P, 3.2, 0.7, c)
		G.after(0.75, function()
			squeeze(5, "AHIA!", 0)
		end, "pinza uno")
		G.after(1.0, function()
			S.anim(0.2, function(a)
				st.open = 0.42 * a
			end)
			heat(0.6)
			S.show("smoke", P + UP * 2, { c = Color3.fromRGB(235, 235, 235), n = 4 })
			S.say(Hg + UP * 3, "SSSS...", c, 0.6)
			S.warn(P, 3.2, 0.6, c)
		end, "pinza riapre")
		G.after(1.6, function()
			heat(1)
			squeeze(5, "AHIA AHIA!", 0)
		end, "pinza due")
		G.after(1.8, function()
			S.say(Hg + UP * 3, "E HOP!", cS, 0.6)
			S.warn(P, 3.2, 0.55, c)
		end, "pinza avviso")
		G.after(2.35, function()
			if not u.alive then
				return
			end
			S.anim(0.25, function(a)
				st.pitch = 1.3 * S.ease.out(a)
			end)
			S.show("label", P + UP * 8, { tx = "FLIP!", c = cS, size = 1.1 })
			S.hit(u, P, 3.2, 6 * k, { knock = 4, up = 38, fx = item.fx, bag = bag })
			S.say(Hg + UP * 5, "SCOTTAVA...", c, 0.5)
		end, "pinza ribalta")
		G.after(2.6, function()
			for i = 1, 2 do
				S.fade(arms[i], 0.3)
				S.fade(tips[i], 0.3)
			end
			S.fade(pin, 0.3)
		end, "pinza fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.pinzaT or 0) then
				return
			end
			pinch(ps, item, w)
		end,
	}
end
