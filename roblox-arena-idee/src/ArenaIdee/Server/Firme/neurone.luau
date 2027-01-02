-- NEURONE (stella L, beam): la sinapsi elettrica resta. Al primo colpo e poi ogni tre, tra te e il nemico
-- spuntano uno dopo l'altro quattro neuroni rosa a stella, collegati da fili. Un impulso giallo salta di
-- neurone in neurone, "BIP! BIP! BIP!", e l'ultimo, sopra la testa del nemico, si accende (il cerchio e'
-- l'avviso): "CORTOCIRCUITO!", una scarica che lo stordisce e lo confonde tra mille punti di domanda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 190)
	local YEL = Color3.fromRGB(255, 235, 80)
	local N = 4

	local function relay(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.relayBusy = G.now() + 2.5
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, item.colors[2] or YEL)
		G.after(0.1, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 20))
			local R = 5
			local A = G.pos(u) + UP * 3
			local pts, nodes, links = {}, {}, {}
			for i = 1, N do
				local f = i / N
				local wig = (i < N) and Vector3.new(0, math.sin(i * 2.1) * 1.5 + 2, 0) or UP * 4.5
				pts[i] = A:Lerp(P + UP * 2, f) + wig
			end
			for i = 1, N do
				local n = { body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cP, neon = true, transp = 1, life = 2.2, cf = CFrame.new(pts[i]) }), arms = {} }
				for j = 1, 3 do
					local cf = CFrame.new(pts[i]) * CFrame.Angles(j * 2.1, j * 1.3, j * 0.7) * CFrame.new(0, 1.1, 0)
					n.arms[j] = S.part({ size = Vector3.new(0.2, 1.4, 0.2), color = cP, neon = true, transp = 1, life = 2.2, cf = cf })
				end
				nodes[i] = n
				if i > 1 then
					local a, b = pts[i - 1], pts[i]
					links[i] = S.part({ size = Vector3.new(0.15, 0.15, (b - a).Magnitude), color = cP, transp = 1, life = 2.2, cf = CFrame.lookAt((a + b) / 2, b) })
				end
				G.after(0.07 * i, function()
					n.body.Transparency = 0
					for j = 1, 3 do
						n.arms[j].Transparency = 0
					end
					if links[i] then
						links[i].Transparency = 0.3
					end
				end, "neurone spunta")
			end
			local spark = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, life = 2.2, cf = CFrame.new(pts[1]) })
			S.say(nodes[1].body, "BIP!", c, 0.4)
			S.warn(P, R, 0.95, c)
			-- l'impulso salta di neurone in neurone
			S.anim(0.75, function(a)
				local x = a * (N - 1)
				local i = math.min(N - 1, math.floor(x) + 1)
				local f = x - (i - 1)
				if spark.Parent then
					spark.CFrame = CFrame.new(pts[i]:Lerp(pts[i + 1], f))
				end
			end)
			for i = 2, N do
				G.after(0.25 * (i - 1) + 0.05, function()
					if nodes[i].body.Parent then
						nodes[i].body.Color = c
						nodes[i].body.Size = Vector3.new(1.9, 1.9, 1.9)
						S.say(nodes[i].body, (i == N) and "BIIIP!" or "BIP!", c, 0.4)
					end
				end, "neurone bip")
			end
			S.seq({
				{ 0.95, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = "CORTOCIRCUITO!", c = c, size = 1.3 })
					S.fx("bolt", { c = c, from = pts[N], to = P })
					S.show("flash", P, { c = c, r = 10 })
					local _, list = S.hit(u, P, R, 11 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = w })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.6, 1, u)
						S.show("glyphs", list[i].u, { tx = "?!?", c = cP, n = 8, mode = "spin" })
					end
				end },
				{ 1.25, function()
					S.fade(spark, 0.3)
					for i = 1, N do
						S.fade(nodes[i].body, 0.4)
						for j = 1, 3 do
							S.fade(nodes[i].arms[j], 0.4)
						end
						if links[i] then
							S.fade(links[i], 0.4)
						end
					end
				end },
			})
		end, "neurone")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.relayBusy or 0) then
				return
			end
			relay(ps, item, w)
		end,
	}
end
