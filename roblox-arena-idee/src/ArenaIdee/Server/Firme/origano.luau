-- ORIGANO (stella S, strike): la spolverata dall'alto resta. In piu' sopra il nemico compare un MAZZETTO di
-- origano secco legato con lo spago, che si sbriciola da solo e gli spolvera addosso i fiocchetti verdi
-- (il cerchio e' l'avviso), mentre una barra si riempie: "QUANTO BASTA?". Quando e' ben condito sale il
-- PROFUMINO: un nastro di profumo verde ondeggia su dal prato e lo solleva in aria come nei cartoni, tutto
-- incantato, "CHE PROFUMINO!"... finche' il mazzetto dice "BASTA COSI'!" e lui ricade giu': "PLUF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OLIVE = Color3.fromRGB(120, 130, 60)
	local DARK = Color3.fromRGB(60, 85, 45)
	local TWINE = Color3.fromRGB(215, 190, 140)
	local NF = 8
	local NS = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cO = item.colors[1] or OLIVE
				local cD = item.colors[2] or DARK
				local c = G.fxColor(item.fx, cO)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local H = P + UP * 9
				local stem = S.part({ size = Vector3.new(0.4, 3, 0.4), color = cD, mat = "Wood", life = L })
				local knot = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.8, 0.8), color = TWINE, mat = "Fabric", life = L })
				local tufts, flakes, scent = {}, {}, {}
				for i = 1, 4 do
					tufts[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.1, 1.4), color = cO, mat = "Grass", life = L })
				end
				for i = 1, NF do
					flakes[i] = S.part({ size = Vector3.new(0.35, 0.1, 0.35), color = (i % 2 == 0) and cO or cD, life = L })
				end
				for i = 1, NS do
					scent[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.5, 1.2), color = cO, transp = 1, life = L })
				end
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cO, transp = 0.2, life = L, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				-- shake = sbriciola, fall = cadono i fiocchi, smell = nastro di profumo visibile
				local st = { shake = 1, fall = true, smell = 0 }
				S.loop(function(dt, t)
					if not stem.Parent then
						return false
					end
					local j = Vector3.new(math.sin(t * 30), 0, math.cos(t * 26)) * 0.25 * st.shake
					stem.CFrame = CFrame.new(H + j + UP * 1.6) * CFrame.Angles(0, 0, 0.1 * math.sin(t * 20) * st.shake)
					knot.CFrame = CFrame.new(H + j + UP * 1.4) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 4 do
						local a = i * math.pi / 2 + t
						tufts[i].CFrame = CFrame.new(H + j + Vector3.new(math.cos(a) * 0.6, -0.2 - (i % 2) * 0.5, math.sin(a) * 0.6))
					end
					for i = 1, NF do
						local f = ((t * 1.3 + i / NF) % 1)
						local a = i * 2.4
						local p = H + Vector3.new(math.cos(a), 0, math.sin(a)) * (0.5 + f * 3) - UP * (f * 8.6)
						flakes[i].CFrame = CFrame.new(p) * CFrame.Angles(t * 5 + i, i, t * 3)
						flakes[i].Transparency = st.fall and 0 or 1
					end
					for i = 1, NS do
						local h = ((t * 0.8 + i / NS) % 1) * 9
						local w = Vector3.new(math.sin(h * 0.9 + t * 3), 0, math.cos(h * 0.7 + t * 2)) * 1.4
						scent[i].CFrame = CFrame.new(P + UP * (0.5 + h) + w)
						scent[i].Transparency = 1 - 0.55 * st.smell
					end
					return S.alive(rec) and u.alive
				end, L)
				S.say(H + UP * 3, "SBRICIOLO...", cO, 0.8)
				S.show("meter", P + UP * 7, { tx = "QUANTO BASTA?", c = cO, dur = 1.3 })
				S.warn(P, 4, 1.3, c)
				S.anim(1.2, function(a)
					local r = 1 + 7 * a
					disc.Size = Vector3.new(0.12, r, r)
				end)
				for i = 1, 2 do
					S.seq({
						{ 0.6 + (i - 1) * 0.5, function()
							if u.alive then
								S.hit(u, P, 4, 2 * k, { knock = 2, fx = item.fx, bag = rec })
								S.show("props", P + UP * 3, { mode = "cube", c = cO, n = 5, size = 0.3 })
							end
						end },
					})
				end
				S.seq({
					{ 1.3, function()
						st.shake = 0
						st.fall = false
						S.say(P + UP * 6, "CHE PROFUMINO!", cO, 0.9)
						S.warn(P, 4, 0.6, c)
						S.anim(0.6, function(a)
							st.smell = a
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("glyphs", P + UP * 5, { tx = "~", c = cO, n = 6, mode = "rise" })
						local _, list = S.hit(u, P, 4, 5 * k, { knock = 2, up = 26, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "charm", 1)
						end
					end },
					{ 2.4, function()
						S.say(stem, "BASTA COSI'!", cD, 0.8)
						S.warn(P, 4.5, 0.6, c)
						S.anim(0.4, function(a)
							st.smell = 1 - a
						end)
					end },
					{ 3.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "PLUF!", c = cD, size = 1 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 4.5, 3 * k, { knock = 10, fx = item.fx, bag = rec })
						S.fade(stem, 0.3)
						S.fade(knot, 0.3)
						S.fade(disc, 0.3)
						for i = 1, 4 do
							S.fade(tufts[i], 0.3)
						end
					end },
				})
			end, "origano")
		end,
	}
end
