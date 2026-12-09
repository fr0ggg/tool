-- MAGLIETTA SOUVENIR (stella R, buff): il cuore stampato ti protegge e ti cura piano, come sempre. In piu' ne
-- vola una seconda, TAGLIA UNICA, grande come una tenda: plana sopra il nemico (il cerchio e' l'avviso) e gli
-- cade addosso, "FLOP!": lui ci resta dentro e le maniche sventolano mentre cerca l'uscita (rallentato). Il
-- cuore stampato sul davanti batte sempre piu' forte, "TU-TUM... TU-TUM...", finche' non salta fuori dalla
-- stoffa come una molla: "BOING!". E la maglietta, sgonfia: "LAVARE A MANO...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(248, 248, 245)
	local RED = Color3.fromRGB(225, 40, 70)

	local function bigShirt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		S.say(u.model, "TAGLIA UNICA!", cR, 0.8)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local L = 3.2
		local body = S.part({ size = Vector3.new(5, 5.2, 3.8), color = cW, mat = "Fabric", life = L })
		local sl = {
			S.part({ size = Vector3.new(2.4, 1.6, 2.6), color = cW, mat = "Fabric", life = L }),
			S.part({ size = Vector3.new(2.4, 1.6, 2.6), color = cW, mat = "Fabric", life = L }),
		}
		local heart = {
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 0.3), color = cR, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 0.3), color = cR, life = L }),
			S.part({ size = Vector3.new(1.25, 1.25, 0.3), color = cR, life = L }),
		}
		-- at: centro della maglietta; flap: maniche; beat: battito del cuore; hz: cuore staccato (posizione)
		local st = { at = G.pos(u) + UP * 6, spin = 0, flap = 0, beat = 0, hz = nil, sag = 0 }
		local face = -d
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.at, st.at + face) * CFrame.Angles(0, st.spin, 0)
			body.CFrame = cf * CFrame.new(0, -st.sag, 0)
			body.Size = Vector3.new(5 + st.sag * 0.6, 5.2 - st.sag, 3.8)
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				local fl = math.sin(t * 16 + i) * 0.5 * st.flap
				sl[i].CFrame = cf * CFrame.new(sg * 3, 1.6 - st.sag, 0) * CFrame.Angles(0, 0, sg * (0.5 + fl))
			end
			local s = 1 + st.beat * (0.25 + 0.25 * math.abs(math.sin(t * 9)))
			local hc = st.hz or (cf * CFrame.new(0, 0.7 - st.sag, -1.95))
			heart[1].CFrame = hc * CFrame.new(-0.42 * s, 0.25 * s, 0)
			heart[2].CFrame = hc * CFrame.new(0.42 * s, 0.25 * s, 0)
			heart[3].CFrame = hc * CFrame.new(0, -0.25 * s, 0) * CFrame.Angles(0, 0, math.pi / 4)
			for j = 1, 3 do
				heart[j].Size = (j == 3) and Vector3.new(1.25, 1.25, 0.3) * s or Vector3.new(1.3, 1.3, 0.3) * s
			end
			return true
		end, L)
		-- vola sopra il nemico girando come un lenzuolo steso
		local a0 = st.at
		S.anim(0.55, function(a)
			st.at = a0:Lerp(P + UP * 9, a) + UP * 3 * math.sin(a * math.pi)
			st.spin = (1 - a) * 8
		end)
		S.warn(P, 3.4, 0.85, c)
		local victim
		S.seq({
			{ 0.7, function()
				S.anim(0.16, function(a)
					st.at = (P + UP * 9):Lerp(P + UP * 2.6, a * a)
				end)
			end },
			{ 0.86, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FLOP!", c = cW, size = 1.2 })
				S.fx("poof", { c = cW, pos = P + UP, r = 3 })
				local _, list = S.hit(u, P, 3.4, 5 * k, { knock = 0, slow = 1.8, fx = item.fx, bag = bag })
				victim = list and list[1] and list[1].u
				st.flap = 1
			end },
			{ 0.9, function()
				-- la maglietta segue chi ci e' finito dentro
				S.loop(function()
					if not body.Parent or st.hz then
						return false
					end
					if victim and victim.alive then
						local vp = G.pos(victim)
						st.at = st.at:Lerp(Vector3.new(vp.X, P.Y + 2.6, vp.Z), 0.3)
					end
					return true
				end, 1.6)
			end },
			{ 1.2, function()
				S.say(st.at + UP * 4, "TU-TUM...", cR, 0.4)
				S.anim(0.8, function(a)
					st.beat = a
				end)
			end },
			{ 1.45, function()
				S.warn(S.ground(st.at), 3.6, 0.7, c)
			end },
			{ 1.65, function()
				S.say(st.at + UP * 4, "TU-TUM...", cR, 0.4)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				local Q = S.ground(st.at)
				local hc = CFrame.lookAt(st.at + UP * 0.7 - d * 1.95, st.at + UP * 0.7 - d * 3)
				st.hz = hc
				S.anim(0.4, function(a)
					st.hz = hc + (UP * 3 - d * 4) * S.ease.out(a)
				end)
				S.show("label", Q + UP * 7, { tx = "BOING!", c = cR, size = 1.4 })
				S.show("confetti", Q + UP * 3, { c = cR, c2 = cW, n = 10 })
				S.hit(u, Q, 3.6, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
				st.flap = 0
				S.anim(0.4, function(a)
					st.sag = 2.4 * a
				end)
			end },
			{ 2.55, function()
				S.say(st.at + UP * 2, "LAVARE A MANO...", cW, 0.6)
			end },
			{ 2.8, function()
				for _, p in ipairs({ body, sl[1], sl[2], heart[1], heart[2], heart[3] }) do
					S.fade(p, 0.3)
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
				bigShirt(ps, item)
			end, "maglietta_souvenir")
		end,
	}
end
