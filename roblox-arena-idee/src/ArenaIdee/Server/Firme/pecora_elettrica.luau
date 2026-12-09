-- PECORA ELETTRICA (stella N, summon): le pecorelle robot caricano come sempre e chi le tocca si addormenta.
-- Ogni tanto una si ferma e diventa una LUCINA DA NOTTE: dalla lana spunta una cupoletta che si accende,
-- "BEEE... NINNA-NANNA!", e sopra il nemico gira un cielo di stelline con una luna tonda (il cerchio e'
-- l'avviso). Lui sbadiglia "AAAH, CHE SONNO..." e la luna gli cade in testa: "TONK!", e si addormenta.
-- La cupoletta si spegne: "BUONANOTTE. BIP."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(110, 140, 255)
	local STAR = Color3.fromRGB(255, 235, 140)
	local MOON = Color3.fromRGB(255, 245, 200)
	local STEEL = Color3.fromRGB(170, 175, 185)

	local function nightlight(me, t, rec)
		local model = me.model
		if rec.nlBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[1] or NIGHT
		local c = G.fxColor(item.fx, cN)
		rec.nlBusy = true
		S.hold(me, 2.8)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		local h = math.clamp(me.height or 3, 2, 6)
		local L = 2.8
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = item.colors[2] or STEEL, mat = "Metal", life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cN, neon = true, transp = 0.25, life = L })
		local stars = {}
		for i = 1, 5 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = STAR, neon = true, life = L })
		end
		local moon = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = MOON, neon = true, life = L })
		local st = { rise = 0, moonY = 9, r = 6, on = true }
		S.loop(function(dt, tt)
			if not (dome.Parent and me.alive) then
				return false
			end
			local top = me.pos + UP * (h * 0.75)
			base.CFrame = CFrame.new(top + UP * (0.2 + st.rise * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
			dome.CFrame = CFrame.new(top + UP * (0.6 + st.rise))
			for i = 1, #stars do
				local a = tt * 2 + i * math.pi * 2 / 5
				if stars[i].Parent then
					stars[i].CFrame = CFrame.new(T + Vector3.new(math.cos(a) * st.r, 5 + math.sin(tt * 4 + i) * 0.6, math.sin(a) * st.r))
				end
			end
			if moon.Parent then
				moon.CFrame = CFrame.new(T + UP * st.moonY + Vector3.new(math.sin(tt * 2) * 0.5, 0, 0))
			end
			return st.on
		end, L)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
			st.r = 6 - 2.5 * a
		end)
		S.say(model, "BEEE... NINNA-NANNA!", cN, 1)
		S.warn(T, 4.5, 1.5, c)
		S.seq({
			{ 0.3, function()
				if dome.Parent then
					S.fx("line", { c = cN, from = dome.Position, to = T + UP * 5, w = 0.4 })
				end
			end },
			{ 0.7, function()
				S.show("glyphs", T + UP * 3, { tx = "Z", c = cN, n = 4 })
				S.say(T + UP * 3, "AAAH, CHE SONNO...", STAR, 0.7)
			end },
			{ 1.2, function()
				S.anim(0.3, function(a)
					st.moonY = 9 - 7.5 * a * a
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T + UP * 6, { tx = "TONK!", c = MOON, size = 1.3 })
					S.show("sparkle", T + UP * 2, { c = STAR, n = 10 })
					local _, list = S.hit(me, T, 4.5, 7 * k, { knock = 8, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "sleep", 1.2)
					end
					S.fade(moon, 0.4)
				end)
			end },
			{ 2.0, function()
				if model.Parent then
					S.say(model, "BUONANOTTE. BIP.", cN, 0.7)
				end
				for i = 1, #stars do
					S.fade(stars[i], 0.4)
				end
				S.fade(dome, 0.5)
				S.fade(base, 0.5)
			end },
			{ 2.8, function()
				st.on = false
				rec.nlBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 26, pause = 2.4, next = G.now() + 0.5, fn = function(me, t)
				return nightlight(me, t, rec)
			end }
		end,
	}
end
