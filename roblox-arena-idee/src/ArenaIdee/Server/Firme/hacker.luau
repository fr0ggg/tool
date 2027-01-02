-- HACKER (stella C): un portatile fluttua davanti a te e trema mentre qualcuno digita velocissimo
-- ("TIC TIC TIC TIC..."). Sullo schermo scorrono righe di codice e sopra compare la barra "HACKING".
-- Intanto sopra i (massimo 3) nemici piu' vicini si accendono colonne di codice verde che piovono e
-- un cerchio verde a terra (l'avviso). Barra piena: "ACCESSO OK!", da ogni colonna parte una scarica:
-- chi e' ancora dentro sfarfalla di quadratini, si blocca ("404!") e prende la scossa.
-- Alla fine il portatile si chiude di scatto ("LOGOUT") e sparisce in un pixel.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 255, 120)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, item.colors[2] or GREEN)
		local RANGE = 30 * math.clamp(sz, 0.8, 1.4)
		local HR = 4 * math.clamp(sz, 0.8, 1.5)

		local P = G.pos(u) + dir * 5 + UP * 2.5
		local lap = S.model(item, { height = 1.6 * sz })
		rec.model = lap
		S.place(lap, S.face(P, -dir))
		S.grow(lap, 0.2, 1, 0.3)
		S.fx("spawn", { pos = P, r = 2, c = c })
		-- bagliore verde dello schermo (che alla fine si chiude)
		local glow = S.part({ size = Vector3.new(1.6 * sz, 1 * sz, 0.05), color = c, neon = true, transp = 0.3, life = 6 })
		rec.bits = { glow }
		local st = { shake = 1, close = 0 }
		S.loop(function(dt, t)
			if not (S.alive(rec) and lap.Parent) then
				S.remove(glow)
				return false
			end
			local jig = Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 0.15 * st.shake
			local cf = S.face(P + UP * math.sin(t * 3) * 0.3 + jig, -dir)
			S.place(lap, cf)
			if glow.Parent then
				glow.CFrame = cf * CFrame.new(0, 0.6 * sz * (1 - st.close), 0.3 * sz) * CFrame.Angles(math.rad(-15 - 75 * st.close), 0, 0)
				glow.Transparency = 0.3 + 0.4 * math.random() * st.shake
			end
			return true
		end, 6.5)

		S.say(lap, "TIC TIC TIC TIC...", c, 1.4)
		S.show("screen", lap, { tx = "ROOT_SUDO_PING_0101_FIREWALL_BYPASS", c = c, dur = 1.6 })
		S.show("meter", lap, { tx = "HACKING", c = c, dur = 1.1 })

		-- bersagli: i 3 nemici piu' vicini (posto bloccato subito, cosi' si puo' scappare)
		local spots = {}
		local list = G.targets(u.team, G.pos(u), RANGE)
		for i = 1, math.min(#list, 3) do
			spots[#spots + 1] = S.ground(G.pos(list[i].u))
		end
		if #spots == 0 then
			spots[1] = S.ground(G.pos(u) + dir * 14)
		end
		for i = 1, #spots do
			S.warn(spots[i], HR, 1.2, c)
			S.show("glyphs", spots[i] + UP * 6, { tx = "01", c = c, mode = "rain", n = 10, dur = 1.3 })
		end

		S.seq({
			{ 1.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.shake = 0.2
				S.say(lap, "ACCESSO OK!", c, 1)
				S.show("label", P + UP * 2.5, { tx = "100%", c = c })
				for i = 1, #spots do
					local p = spots[i]
					S.fx("bolt", { c = c, from = P, to = p + UP })
					local n, hit = S.hit(u, p, HR, 11 * k, { knock = 6, fx = item.fx, bag = rec })
					for j = 1, math.min(#hit, 3) do
						local o = hit[j].u
						S.status(o, "freeze", 1, 1, u)
						S.show("glitch", o, { c = c, dur = 1 })
					end
					if n > 0 then
						S.show("label", p + UP * 4, { tx = "404!", c = c })
					else
						S.fx("pop", { pos = p, r = 2, c = c })
					end
				end
			end },
			-- chiusura: lo schermo si abbassa di scatto, poi un pixel
			{ 2.4, function()
				if not lap.Parent then
					return
				end
				st.shake = 0
				S.say(lap, "LOGOUT", c, 0.8)
				S.anim(0.2, function(a)
					st.close = a
				end)
			end },
			{ 2.9, function()
				if lap.Parent then
					S.show("sparkle", P, { c = c, n = 6 })
					S.fade(lap, 0.3)
				end
				S.remove(glow, 0.3)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.5
			rec.expires = G.now() + 3.5
			local u = S.owner(rec)
			if not u then
				return
			end
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
