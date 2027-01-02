-- LUNA ROSSA (stella J, potenziamento): i tuoi colpi diventano piu' forti come sempre. In piu' sopra il
-- nemico sorge una luna rossa tonda come un biscotto: "CHE LUNA... GUSTOSA!". Qualcuno nel buio le da'
-- un morso alla volta ("GNAM!") e ogni briciola rossa cade sul nemico dentro il suo cerchio. Quando resta
-- solo uno spicchio, "ULTIMO BOCCONE!": quel che resta della luna gli piomba addosso con un gran "SBAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(190, 40, 35)
	local NIGHT = Color3.fromRGB(22, 16, 38)

	local function biscotto(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local R = 3.2 * math.clamp(item.size or 1, 0.8, 1.4)
		local d = G.flatDir(G.pos(u), G.pos(e))
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { pos = S.ground(G.pos(e)) + UP * 3 }
		local moon = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = c, mat = "Slate", life = 4.4 })
		local bites = {}
		local offs = {}
		local function put()
			if moon.Parent then
				moon.CFrame = CFrame.new(st.pos)
			end
			for i = 1, #bites do
				if bites[i].Parent then
					bites[i].CFrame = CFrame.new(st.pos + offs[i])
				end
			end
		end
		put()
		S.say(u.model, "CHE LUNA... GUSTOSA!", c, 0.9)
		-- sorge da terra fino in alto
		S.anim(0.6, function(a)
			st.pos = S.ground(G.pos(e)) + UP * (3 + 11 * S.ease.out(a)) - d * 1
			put()
		end)
		-- un morso: si "mangia" un pezzo del bordo e la briciola cade sul nemico
		local function morso(i)
			if not (u.alive and e.alive and moon.Parent) then
				return
			end
			local ang = i * 2.1 + 0.4
			local off = (side * math.cos(ang) + UP * math.sin(ang)) * R * 1.05 - d * R * 0.3
			local Q = S.ground(G.pos(e))
			S.warn(Q, 3.5, 0.6, c)
			S.show("label", st.pos + off + UP * 2, { tx = "GNAM!", c = c, size = 0.9 })
			offs[#offs + 1] = off
			bites[#bites + 1] = S.part({ shape = "Ball", size = Vector3.new(R * 1.1, R * 1.1, R * 1.1), color = NIGHT, life = 4.4 })
			put()
			local crumb = S.part({ size = Vector3.new(1.2, 1, 1.2), color = c, mat = "Slate", life = 0.8 })
			S.fly(crumb, st.pos + off, Q + UP * 0.6, 0.6, 0, function()
				S.remove(crumb)
				if not u.alive then
					return
				end
				S.fx("pop", { pos = Q + UP, r = 2.5, c = c })
				S.hit(u, Q, 3.5, 4 * k, { knock = 12, fx = item.fx, bag = bag })
			end, 2)
		end
		S.seq({
			{ 0.7, function() morso(1) end },
			{ 1.3, function() morso(2) end },
			{ 1.9, function() morso(3) end },
			{ 2.6, function()
				if not (u.alive and e.alive and moon.Parent) then
					return
				end
				local Q = S.ground(G.pos(e))
				S.warn(Q, 5, 0.7, c)
				S.say(st.pos + UP * (R + 2), "ULTIMO BOCCONE!", c, 0.7)
				local from = st.pos
				G.after(0.45, function()
					S.anim(0.25, function(a)
						st.pos = from:Lerp(Q + UP * R * 0.6, a * a)
						put()
					end, function()
						if not u.alive then
							return
						end
						S.show("label", Q + UP * 6, { tx = "SBAM!", c = c, size = 1.4 })
						S.fx("crater", { pos = Q, r = 4 })
						S.shake(Q, 1)
						S.hit(u, Q, 5, 8 * k, { knock = 30, up = 12, fx = item.fx, bag = bag })
						S.fade(moon, 0.6)
						for i = 1, #bites do
							S.fade(bites[i], 0.4)
						end
					end)
				end, "luna_rossa")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			biscotto(ps, item)
		end,
	}
end
