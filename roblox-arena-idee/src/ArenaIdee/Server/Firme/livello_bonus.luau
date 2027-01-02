-- LIVELLO BONUS (stella M, aura): la cura, le monete e la forza in piu' restano. In piu' sotto il nemico
-- si accende un PAVIMENTO SEGRETO di nove piastrelle d'oro: "STANZA BONUS!", parte il conto alla rovescia
-- e piovono monete (quelle che cadono vicino a te ti curano). Ma il tempo finisce: "TEMPO SCADUTO!",
-- il cerchio lampeggia e tutte le piastrelle si ribaltano come botole, sparando il nemico fuori dal livello.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local PURPLE = Color3.fromRGB(150, 70, 230)
	local T = 3.2

	local function room(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cP = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local tiles = {}
		for ix = -1, 1 do
			for iz = -1, 1 do
				local C = P + (d * ix + side * iz) * 3.2 + UP * 0.2
				local odd = (ix + iz) % 2 == 0
				tiles[#tiles + 1] = {
					H = C + d * 1.5,
					p = S.part({ size = Vector3.new(3, 0.4, 3), color = odd and cG or cP, neon = odd, life = T }),
				}
			end
		end
		local st = { ang = 0 }
		S.loop(function()
			if not tiles[1].p.Parent then
				return false
			end
			for i = 1, #tiles do
				tiles[i].p.CFrame = CFrame.lookAt(tiles[i].H, tiles[i].H + d) * CFrame.Angles(-st.ang, 0, 0) * CFrame.new(0, 0, 1.5)
			end
			return true
		end, T)
		S.show("label", P + UP * 7, { tx = "STANZA BONUS!", c = cG, size = 1.1 })
		S.show("count", P + UP * 4, { n = 3, tx = "TEMPO SCADUTO!", c = cP, dur = 2.7 })
		-- pioggia di monete: chi cade vicino a te diventa cura
		for i = 1, 4 do
			G.after(0.15 + i * 0.25, function()
				if not u.alive then
					return
				end
				local a = i * 1.9
				local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * 0.6
				local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = cG, mat = "Metal", life = 2 })
				S.fly(coin, to + UP * 12, to, 0.45, 0, function()
					S.say(coin, "DIN!", cG, 0.3)
					S.fly(coin, coin.Position, G.pos(u) + UP * 2, 0.4, 4, function()
						S.remove(coin)
						if u.alive then
							G.heal(u, 3 * math.min(k, 1.5), u)
							S.show("glyphs", u, { tx = "+", c = cG, n = 3 })
						end
					end)
				end, 6)
			end, "livello_bonus moneta")
		end
		S.seq({
			{ 1.3, function()
				S.warn(P, 5, 0.75, c)
				S.say(P + UP * 6, "ULTIMI SECONDI!", Color3.fromRGB(255, 80, 80), 0.7)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.ang = 1.9 * a
				end)
				S.show("label", P + UP * 6, { tx = "BOTOLA!", c = c, size = 1.3 })
				S.show("confetti", P + UP * 2, { c = cG, c2 = cP, n = 20 })
				S.hit(u, P, 5, 13 * k, { knock = 14, up = 24, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				for i = 1, #tiles do
					S.fade(tiles[i].p, 0.35)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.05, function()
				room(ps, item)
			end, "livello_bonus")
		end,
	}
end
