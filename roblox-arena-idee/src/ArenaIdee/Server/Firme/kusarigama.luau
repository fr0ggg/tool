-- KUSARIGAMA (stella J, melee): i colpi di falce a catena restano. Al primo colpo e poi ogni quattro lanci il
-- peso dritto verso il cielo, "SU!", e la catena si srotola anello dopo anello, "CLINK CLINK CLINK...". Poi
-- niente... sopra il nemico compare un "...?" e a terra cresce un'ombra (l'avviso). "FIUUU... TUNF!": il peso
-- ricade su di lui e tutta la catena gli piove addosso ammucchiandosi a spire attorno ai piedi, che lo
-- rallenta. Alla fine dai uno strattone, "TIRA!", e la catena torna da te strisciando via di colpo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(120, 125, 135)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local SHADOW = Color3.fromRGB(20, 20, 25)
	local NL = 8

	local function skyDrop(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or IRON
		local c = G.fxColor(item.fx, item.colors[2] or STEEL)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c1, mat = "Metal", life = L })
		local chain = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, mat = "Metal", life = L })
		local st = { pos = G.pos(u) + UP * 2, chain = true }
		S.loop(function()
			if not (ball.Parent and u.alive) then
				S.remove(chain)
				return false
			end
			ball.CFrame = CFrame.new(st.pos)
			if st.chain and chain.Parent then
				local hand = G.pos(u) + UP * 1.5
				local len = math.max(0.2, (st.pos - hand).Magnitude)
				chain.Size = Vector3.new(0.25, 0.25, len)
				chain.CFrame = CFrame.lookAt((hand + st.pos) / 2, st.pos)
			end
			return true
		end, L)
		S.say(u.model, "SU!", c, 0.5)
		S.show("label", G.pos(u) + UP * 6, { tx = "CLINK CLINK CLINK...", c = c, size = 0.7 })
		local from = st.pos
		S.anim(0.45, function(a)
			st.pos = from:Lerp(from + UP * 45, S.ease.out(a))
		end, function()
			st.chain = false
			S.remove(chain)
		end)
		-- l'ombra che cresce e il punto di domanda
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = SHADOW, transp = 0.4, life = 2 })
		local links = {}
		S.seq({
			{ 0.6, function()
				S.say(P + UP * 6, "...?", c, 0.8)
				S.warn(P, 3, 1.05, c)
				S.anim(1, function(a)
					if shadow.Parent then
						shadow.Size = Vector3.new(0.1, 0.5 + 3.5 * a, 0.5 + 3.5 * a)
						shadow.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
			end },
			{ 1.4, function()
				S.show("label", P + UP * 8, { tx = "FIUUU...", c = c, size = 0.8 })
				local top = P + UP * 40
				S.anim(0.25, function(a)
					st.pos = top:Lerp(P + UP * 0.8, a * a)
				end, function()
					S.remove(shadow)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "TUNF!", c = c1, size = 1.3 })
					S.fx("thud", { pos = P, r = 3 })
					S.shake(P, 0.6)
					S.hit(u, P, 3, 7 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = w })
					-- la catena piove a spire attorno ai suoi piedi
					for i = 1, NL do
						local ang = i * 1.3
						local r = 1.2 + (i % 3) * 0.5
						local at = P + Vector3.new(math.cos(ang) * r, 0.2 + i * 0.12, math.sin(ang) * r)
						local link = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = c, mat = "Metal", life = 1.6 })
						links[i] = link
						S.fly(link, at + UP * 12, at, 0.2 + i * 0.03, 0)
					end
					S.warn(P, 3, 0.75, c)
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "CATENA A MUCCHIO!", c = c, size = 0.9 })
				S.hit(u, P, 3, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				-- lo strattone: tutto torna da te strisciando
				S.say(u.model, "TIRA!", c, 0.5)
				S.hit(u, P, 3, 4 * k, { knock = 18, up = 6, fx = item.fx, bag = w })
				local hand = G.pos(u) + UP * 1.5
				for i = 1, NL do
					local link = links[i]
					if link and link.Parent then
						S.fly(link, link.Position, hand, 0.3, 1, function()
							S.remove(link)
						end)
					end
				end
				local b0 = st.pos
				S.anim(0.3, function(a)
					st.pos = b0:Lerp(hand, a) + UP * (1.5 * 4 * a * (1 - a))
				end, function()
					S.remove(ball)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.cordaT or -10) < 3.5 then
				return
			end
			w.cordaT = G.now()
			skyDrop(ps, item, w)
		end,
	}
end
