-- ASSORBIMENTO DI ENERGIA (stella Q, buff): l'energia dei colpi ti entra dentro e ti ricarica, come sempre.
-- In piu' da te al nemico si allunga una CANNUCCIA PIEGHEVOLE gigante a righe gialle e bianche: "CHE SETE...".
-- Tre "SLURP!": tre palline di luce corrono lungo la cannuccia verso di te (ognuna gli toglie un po' di
-- energia e la da' a te; ogni colpo che prendi intanto ti fa dire "GNAM!" e fa piu' grande il finale). Poi
-- "PFFF!": soffi dentro la cannuccia e in fondo si gonfia una bollona dorata che gli scoppia in faccia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 235, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GOLD = Color3.fromRGB(255, 200, 70)
	local N = 8

	local function straw(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local st = { len = 0, extra = 0 }
		-- i punti della cannuccia: dalla tua bocca, su in un arco, giu' fino al nemico
		local function pt(a)
			local A = G.pos(u) + UP * 1.4
			local B = P + UP * 2.2
			return A:Lerp(B, a) + UP * (math.sin(a * math.pi) * 3)
		end
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = (i % 2 == 0) and cW or cY, transp = 1, life = 3.4 })
		end
		S.loop(function()
			if not (segs[1].Parent and u.alive) then
				return false
			end
			for i = 1, N do
				local a0, a1 = (i - 1) / N * st.len, i / N * st.len
				local p0, p1 = pt(a0), pt(a1)
				local L = (p1 - p0).Magnitude
				if L > 0.05 then
					segs[i].Transparency = 0
					segs[i].Size = Vector3.new(L + 0.1, 0.5, 0.5)
					segs[i].CFrame = CFrame.lookAt((p0 + p1) / 2, p1) * CFrame.Angles(0, math.pi / 2, 0)
				else
					segs[i].Transparency = 1
				end
			end
			return true
		end, 3.4)
		S.anim(0.4, function(a)
			st.len = S.ease.out(a)
		end)
		S.say(u.model, "CHE SETE...", cY, 0.8)
		S.warn(P, 3.5, 0.75, c)
		-- ogni colpo che prendi intanto: piu' energia per il finale
		local stop = S.onHurt(u, function(amount)
			if st.extra < 3 and amount and amount > 0 then
				st.extra = st.extra + 1
				S.say(u.model, "GNAM!", cY, 0.4)
			end
		end, 2.6)
		for i = 1, 3 do
			G.after(0.75 + (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = 0.6, cf = CFrame.new(pt(1)) })
				S.anim(0.3, function(a)
					if ball.Parent then
						ball.CFrame = CFrame.new(pt(1 - a))
					end
				end, function()
					S.remove(ball)
				end)
				S.show("label", P + UP * (5 + i * 0.4), { tx = "SLURP!", c = cY, size = 0.8 + i * 0.1 })
				local n = S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
				if n and n > 0 then
					G.heal(u, 3, u)
				end
			end, "assorbimento slurp")
		end
		local bub
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.5, 0.7, c)
				S.say(u.model, "PFFF!", cW, 0.6)
				bub = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, mat = "Glass", transp = 0.35, life = 1.2, cf = CFrame.new(pt(1)) })
				local R = 5 + st.extra
				S.anim(0.7, function(a)
					if bub.Parent then
						local r = 0.5 + R * S.ease.out(a)
						bub.Size = Vector3.new(r, r, r)
						bub.CFrame = CFrame.new(pt(1) + UP * (r * 0.2))
					end
				end)
			end },
			{ 2.3, function()
				stop()
				if bub then
					S.remove(bub)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "POP!", c = c, size = 1.4 })
				S.show("sparkle", P + UP * 2, { c = c, n = 12 })
				S.fx("nova", { c = c, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, (6 + st.extra * 1.5) * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.len = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			straw(ps, item)
		end,
	}
end
