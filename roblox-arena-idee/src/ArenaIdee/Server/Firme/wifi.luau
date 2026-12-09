-- WIFI (stella D): ti spunta un'antenna in testa con tre tacche di segnale vuote. "BIP BIP": tre ondate di
-- segnale a ventaglio verso il nemico (prima si accendono i cerchi lungo il ventaglio = avviso). Chi viene
-- preso si ritrova la faccia coperta di notifiche ("1 NUOVO MESSAGGIO", punti esclamativi) e resta confuso.
-- Ogni ondata riempie una tacca: con tre tacche piene "CONNESSO!" e scatti via velocissimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 170, 255)
	local GREY = Color3.fromRGB(110, 110, 120)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local NOTES = { "1 NUOVO MESSAGGIO", "99+ NOTIFICHE", "AGGIORNAMENTO!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local c = G.fxColor(item.fx, cols[2] or BLUE)
			local range = 16 * math.clamp(item.size or 1, 0.8, 1.4)
			-- antenna e tacche che seguono la testa
			local pole = S.part({ size = Vector3.new(0.15, 1.6, 0.15), color = cols[1] or WHITE, mat = "Metal", life = 6.5 })
			local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = 6.5 })
			local bars = {}
			for i = 1, 3 do
				bars[i] = S.part({ size = Vector3.new(0.3, 0.3 + i * 0.3, 0.15), color = GREY, life = 6.5 })
			end
			local full = 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and u and u.alive and u.root and pole.Parent) then
					S.remove(pole)
					S.remove(tip)
					for i = 1, 3 do
						S.remove(bars[i])
					end
					return false
				end
				local cf = u.root.CFrame
				pole.CFrame = cf * CFrame.new(0, 3.3, 0)
				local blink = (math.floor(t * 4) % 2 == 0) and 0 or 0.5
				tip.CFrame = cf * CFrame.new(0, 4.2, 0)
				tip.Transparency = blink
				for i = 1, 3 do
					bars[i].CFrame = cf * CFrame.new(-0.6 + i * 0.4, 4.6 + i * 0.15, 0)
				end
				return true
			end, 6.5)

			local function wave(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 45)
				local from = G.pos(u)
				local d = t and G.flatDir(from, G.pos(t)) or S.dir(u)
				S.say(tip, "BIP BIP!", c, 0.6)
				for i = 1, 3 do
					S.warn(S.ground(from + d * (range * i / 3.4)), 1.5 + i, 0.6, c)
				end
				S.seq({ { 0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("cone", { c = c, dir = d, from = from, range = range })
					S.show("ring", from, { c = c, r = range * 0.6, n = 2 })
					local cosA = math.cos(math.rad(30))
					local list = G.targets(u.team, from, range)
					for i = 1, #list do
						local o = list[i].u
						if G.flatDir(from, G.pos(o)):Dot(d) >= cosA or list[i].d < 2 then
							S.hitOne(u, o, 6 * k, { knock = 15, fx = item.fx, bag = rec })
							S.status(o, "confuse", 1.2, 1, u)
							S.show("glyphs", o, { tx = "!", c = c, mode = "burst", n = 10 })
							S.show("holo", o, { tx = NOTES[n], c = WHITE, dur = 1.2 })
						end
					end
					full = n
					if bars[n] and bars[n].Parent then
						bars[n].Color = c
						bars[n].Material = Enum.Material.Neon
					end
				end } })
			end

			S.seq({
				{ 0.3, function()
					wave(1)
				end },
				{ 1.7, function()
					wave(2)
				end },
				{ 3.1, function()
					wave(3)
				end },
				{ 4.0, function()
					if not (S.alive(rec) and u.alive and full >= 3) then
						return
					end
					S.say(u.model, "CONNESSO!", c, 0.9)
					S.show("meter", u, { tx = "100%", c = c, dur = 0.5 })
					G.buff(u, "speed", 1.7, 2.2)
					S.fx("dash", { model = u.model, c = c })
					S.show("sparkle", u, { c = c, n = 10 })
				end },
			})
		end,
	}
end
