-- CAMERINO (stella P, transform): entri nel camerino ed esci vestito da supereroe, come sempre. In piu'
-- sopra il nemico cala l'anello della tenda di prova (l'ombra a terra e' l'avviso) e "SWISH!" la tenda gli
-- si chiude attorno: "OCCUPATO!". Da sopra la tenda gli piovono dentro tre maglioni enormi, "PROVA QUESTO!",
-- "E QUESTO!", "NO, QUESTO!" (ogni capo ha il suo cerchio). Poi la tenda si spalanca di colpo e lui schizza
-- fuori vestito a strati: "TI STA A PENNELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 50)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local CLOTH = { Color3.fromRGB(90, 170, 255), Color3.fromRGB(255, 140, 200), Color3.fromRGB(140, 220, 110) }
	local TEXTS = { "PROVA QUESTO!", "E QUESTO!", "NO, QUESTO!" }
	local N = 8

	local function booth(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local R = 3.4
		local rails, cloth = {}, {}
		for i = 1, N do
			rails[i] = S.part({ size = Vector3.new(0.3, 0.3, 2.8), color = cG, mat = "Metal", life = L })
			cloth[i] = S.part({ size = Vector3.new(0.4, 6.5, 0.15), color = cR, mat = "Fabric", life = L })
		end
		local st = { y = 16, close = 0 }
		S.loop(function(dt, t)
			if not rails[1].Parent then
				return false
			end
			local top = P + UP * st.y
			for i = 1, N do
				local a = (i - 0.5) * math.pi * 2 / N
				local m = top + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 0.924
				rails[i].CFrame = CFrame.lookAt(m, m + Vector3.new(-math.sin(a), 0, math.cos(a)))
				local b = a * st.close
				local out = Vector3.new(math.cos(b), 0, math.sin(b))
				local q = top + out * R * 0.924 - UP * 3.4
				cloth[i].Size = Vector3.new(0.4 + 2.3 * st.close, 6.5, 0.15)
				cloth[i].CFrame = CFrame.lookAt(q, q + out) * CFrame.Angles(0, 0, math.sin(t * 6 + i) * 0.04)
			end
			return true
		end, L)
		S.warn(P, R, 0.75, c)
		S.anim(0.45, function(a)
			st.y = 16 - 8.8 * S.ease.out(a)
		end)
		local clothes = {}
		S.seq({
			{ 0.5, function()
				S.say(P + UP * 9, "OCCUPATO!", cG, 0.8)
				S.anim(0.22, function(a)
					st.close = a
				end)
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SWISH!", c = cR, size = 0.9 })
				S.hit(u, P, R, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
			end },
		})
		-- tre maglioni lanciati da sopra la tenda
		for i = 1, 3 do
			local tHit = 1.2 + (i - 1) * 0.45
			S.seq({
				{ tHit - 0.55, function()
					if not (u.alive and rails[1].Parent) then
						return
					end
					S.warn(P, 2.8, 0.55, CLOTH[i])
					local side = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1))
					local g = S.part({ size = Vector3.new(3, 0.5, 2.4), color = CLOTH[i], mat = "Fabric", life = L })
					clothes[i] = g
					S.say(P + UP * 10 + side * 4, TEXTS[i], CLOTH[i], 0.6)
					S.fly(g, P + UP * 12 + side * 6, P + UP * (1.2 + i * 0.45), 0.5, 4)
				end },
				{ tHit, function()
					if not u.alive then
						return
					end
					S.fx("poof", { c = CLOTH[i], pos = P + UP * 2, r = 2 })
					S.hit(u, P, 2.8, 3 * k, { knock = 2, fx = item.fx, bag = bag })
				end },
			})
		end
		S.seq({
			{ 2.4, function()
				S.warn(P, 4.5, 0.6, cR)
				S.say(P + UP * 9, "PRONTO?", cG, 0.5)
			end },
			{ 3.0, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.close = 1 - a
				end)
				S.show("label", P + UP * 7, { tx = "TI STA A PENNELLO!", c = cG, size = 1.2 })
				S.show("confetti", P + UP * 3, { c = cR, c2 = cG, n = 14 })
				S.hit(u, P, 4.5, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
				for i = 1, 3 do
					local g = clothes[i]
					if g and g.Parent then
						local out = Vector3.new(math.cos(i * 2.1 + 1), 0, math.sin(i * 2.1 + 1))
						S.fly(g, g.Position, S.ground(P + out * 7) + UP * 0.3, 0.45, 3)
						S.fade(g, 0.6)
					end
				end
			end },
			{ 3.25, function()
				S.anim(0.3, function(a)
					st.y = 7.2 + 10 * a
				end)
				for i = 1, N do
					S.fade(rails[i], 0.3)
					S.fade(cloth[i], 0.3)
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
			G.after(0.15, function()
				booth(ps, item)
			end, "camerino")
		end,
	}
end
