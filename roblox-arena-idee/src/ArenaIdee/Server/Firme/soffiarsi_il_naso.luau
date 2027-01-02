-- SOFFIARSI IL NASO (stella O, shoot): le soffiate a trombetta restano. Al primo colpo e poi ogni quattro
-- tiri fuori un FAZZOLETTONE a quadretti e ti soffi il naso in tre tempi: "pro...", "PRO...", e il fazzoletto
-- si gonfia come un palloncino a ogni nota, mentre davanti a te si accende la corsia. "PROOOOT!": un
-- trombone di anelli spinge via il nemico, poi il fazzoletto gli vola in testa come un lenzuolino da
-- fantasma ("CHI HA SPENTO LA LUCE?!") e alla fine fa "prot!" e sparisce in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SKY = Color3.fromRGB(120, 190, 250)

	local function honk(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.nasoT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cA = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cA)
		local A = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		local B = S.ground(A + d * 24)
		local L = 3.4
		local hanky = S.part({ size = Vector3.new(2.6, 2.6, 0.12), color = cW, mat = "Fabric", life = L })
		local stripe = S.part({ size = Vector3.new(2.7, 0.35, 0.14), color = cA, mat = "Fabric", life = L })
		local puff = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cW, mat = "Fabric", life = L })
		-- mode: "face" davanti al naso, "fly" in volo, "head" in testa al nemico; inf = quanto e' gonfio
		local st = { mode = "face", inf = 0, pos = A, wob = 0 }
		S.loop(function(dt, t)
			if not hanky.Parent then
				return false
			end
			local cf
			if st.mode == "face" then
				local f = G.pos(u) + UP * 2.2 + d * 1.4
				cf = CFrame.lookAt(f, f + d)
			elseif st.mode == "head" and e.alive then
				local h = G.pos(e) + UP * 3.4
				cf = CFrame.new(h) * CFrame.Angles(math.pi / 2, t * 2, 0) * CFrame.Angles(math.sin(t * 9) * 0.15, 0, 0)
			else
				cf = CFrame.new(st.pos) * CFrame.Angles(t * 5, t * 3, 0)
			end
			local s = 1 + st.inf * 0.5
			hanky.Size = Vector3.new(2.6 * s, 2.6 * s, 0.12)
			hanky.CFrame = cf
			stripe.Size = Vector3.new(2.7 * s, 0.35, 0.14)
			stripe.CFrame = cf * CFrame.new(0, -1.1 * s, 0)
			local r = 0.3 + 2.4 * st.inf + math.sin(t * 40) * st.wob
			puff.Size = Vector3.new(r, r, r)
			puff.CFrame = cf * CFrame.new(0, 0, -0.2 - r / 2)
			puff.Transparency = st.inf > 0.02 and 0 or 1
			return u.alive
		end, L)
		local notes = { "pro...", "PRO..." }
		for i = 1, 2 do
			G.after((i - 1) * 0.4, function()
				S.say(u.model, notes[i], cA, 0.4)
				S.anim(0.3, function(a)
					st.inf = (i - 1 + S.ease.back(a)) * 0.45
				end)
			end, "naso nota")
		end
		-- avviso: la corsia accesa davanti a te
		local mid = (A + B) / 2
		S.part({ size = Vector3.new(4.5, 0.1, 24), color = c, neon = true, transp = 0.65, life = 0.9, cf = CFrame.lookAt(S.ground(mid) + UP * 0.08, S.ground(mid) + UP * 0.08 + d) })
		S.warn(P, 4, 0.9, c)
		G.after(0.6, function()
			st.wob = 0.15
		end, "naso trema")
		G.after(0.95, function()
			st.wob = 0
			if not u.alive then
				return
			end
			st.inf = 0
			S.show("label", A + UP * 6 + d * 3, { tx = "PROOOOT!", c = cA, size = 1.4 })
			for i = 1, 4 do
				S.show("ring", A:Lerp(B, i / 5) + UP * 2.5, { c = cA, r = 2 + i * 0.6, n = 1, dur = 0.4 })
			end
			S.line(u, A + d * 1.5, B, 2.5, 7 * k, { knock = 34, fx = item.fx, bag = bag })
			st.pos = hanky.Position
			st.mode = "fly"
			local from = st.pos
			S.anim(0.5, function(a)
				local to = e.alive and (G.pos(e) + UP * 3.4) or P
				st.pos = from:Lerp(to, a) + UP * 4 * math.sin(a * math.pi)
			end, function()
				if e.alive and (G.pos(e) - P).Magnitude < 30 then
					st.mode = "head"
					S.say(G.pos(e) + UP * 6, "CHI HA SPENTO LA LUCE?!", cW, 1)
					S.status(e, "confuse", 1.2, 1, u)
					S.warn(S.ground(G.pos(e)), 3.5, 0.8, c)
				end
			end)
		end, "naso proot")
		G.after(2.35, function()
			if not u.alive then
				return
			end
			if st.mode == "head" and e.alive then
				local Q = S.ground(G.pos(e))
				S.show("label", Q + UP * 6, { tx = "prot!", c = cA, size = 0.9 })
				S.show("smoke", Q + UP * 3, { c = cW, n = 5 })
				S.hit(u, Q, 3.5, 4 * k, { knock = 14, up = 8, fx = item.fx, bag = bag })
			end
			S.fx("poof", { pos = hanky.Position, r = 2, c = cW })
			S.remove(hanky)
			S.remove(stripe)
			S.remove(puff)
		end, "naso via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.nasoT or 0) then
				return
			end
			honk(ps, item, w)
		end,
	}
end
