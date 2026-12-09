-- MEDAGLIA (stella G, buff): la carica di forza normale resta. In piu' la medaglia diventa GIGANTE e
-- tu la fai roteare per il nastro come un lanciatore: due giri attorno a te (prima si accende l'anello
-- d'avviso) e chi sta nel giro prende una nastrata. Poi "LANCIO!": la molli e lei vola sul nemico
-- (cerchio d'avviso), si pianta per terra di taglio con un "ORO!" e un'onda di coriandoli dorati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local RIBBON = Color3.fromRGB(210, 40, 50)

	local function hammer(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local L = 10 * sz
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.4, 3.4) * sz, color = c, mat = "Metal", life = 4 })
		local star = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6) * sz, color = item.colors[2] or RIBBON, life = 4 })
		local rib = S.part({ size = Vector3.new(0.6, 0.1, 1), color = item.colors[2] or RIBBON, mat = "Fabric", life = 4 })
		local st = { ang = 0, len = 1.5, free = false }
		local function put()
			if not (disc.Parent and u.root) then
				return nil
			end
			local hand = G.pos(u) + UP * 1
			local p = hand + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.len
			disc.CFrame = CFrame.lookAt(p, hand)
			star.CFrame = disc.CFrame
			local d = (p - hand).Magnitude
			rib.Size = Vector3.new(0.6 * sz, 0.1, math.max(0.2, d))
			rib.CFrame = CFrame.lookAt((hand + p) / 2, p)
			return p
		end
		S.say(u.model, "GIRA... GIRA...!", c, 1)
		S.warn(S.ground(G.pos(u)), L + 1.5, 0.6, c)
		-- due giri: la medaglia si allontana e spazza tutto il giro
		local seen, last = {}, nil
		S.loop(function(dt, t)
			if not (u.alive and disc.Parent) or st.free then
				return false
			end
			st.len = 1.5 + (L - 1.5) * math.min(1, t / 0.6)
			st.ang = st.ang + dt * (4 + t * 6)
			local p = put()
			if t > 0.6 and p and last then
				S.sweep(u, last, p, 2.2, 5 * k, { knock = 30, fx = item.fx, bag = bag }, seen)
			end
			last = p
			return t < 1.7
		end, 2)
		S.seq({
			-- mira bloccata sul nemico
			{ 1.1, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				st.P = e and S.ground(G.pos(e)) or S.front(u, 18, ps.aim)
				S.warn(st.P, 5, 0.9, c)
			end },
			{ 1.7, function()
				if not (u.alive and disc.Parent and st.P) then
					return
				end
				st.free = true
				S.remove(rib)
				S.say(u.model, "LANCIO!", c, 0.7)
				local from = disc.Position
				local P = st.P
				local face = G.flatDir(from, P)
				S.anim(0.3, function(a)
					if disc.Parent then
						local p = from:Lerp(P + UP * 1.7 * sz, a) + UP * (8 * 4 * a * (1 - a))
						disc.CFrame = S.face(p, face) * CFrame.Angles(a * 12, 0, 0)
						star.CFrame = disc.CFrame
					end
				end, function()
					if not u.alive then
						return
					end
					if disc.Parent then
						disc.CFrame = S.face(P + UP * 1.4 * sz, face)
						star.CFrame = disc.CFrame
					end
					S.show("label", P + UP * 6, { tx = "ORO!", c = c, size = 1.4 })
					S.show("confetti", P + UP * 3, { c = c, c2 = RIBBON, n = 24 })
					S.fx("nova", { c = c, pos = P, r = 5 })
					S.shake(P, 1)
					S.hit(u, P, 5, 9 * k, { knock = 30, up = 25, fx = item.fx, bag = bag })
				end)
			end },
			{ 3.0, function()
				S.fade(disc, 0.5)
				S.fade(star, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hammer(ps, item)
		end,
	}
end
