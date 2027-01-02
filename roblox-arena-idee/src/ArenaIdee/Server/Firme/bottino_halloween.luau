-- SACCHETTO DI DOLCETTI (stella T, buff): ti abbuffi di caramelle, ti curi e corri piu' veloce, come sempre.
-- In piu' dal sacchetto salta fuori una CARAMELLONA incartata che rotola fino al nemico: "DOLCETTO A ROTELLE!". Le due
-- codine della carta si srotolano e girano come eliche, "ZZZRRR!": la caramella gli ronza attorno e lo
-- punzecchia (il cerchio e' l'avviso), poi decolla come un elicotterino e se lo porta su: "DECOLLO!". In cima
-- la carta si apre di colpo e piovono giu' cartine colorate: "SORPRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local BLACK = Color3.fromRGB(35, 30, 40)
	local PURPLE = Color3.fromRGB(150, 70, 210)
	local LIME = Color3.fromRGB(150, 230, 80)

	local function candy(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local cK = item.colors[2] or BLACK
		local cP = item.colors[3] or PURPLE
		local c = G.fxColor(item.fx, cP)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local sack = S.prop("container", "bag", { cO, cK }, 1.8)
		local S0 = O + side * 2.5
		S.place(sack, S.face(S0, d))
		S.remove(sack, 1.2)
		local body = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 1.6), color = cP, life = L })
		local stripe = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.7, 1.7), color = LIME, life = L })
		local ends = {}
		for i = 1, 4 do
			ends[i] = S.part({ size = Vector3.new(0.15, 0.5, 1.8), color = (i <= 2) and cO or LIME, life = L })
		end
		-- roll = rotolata verso il nemico, orb = giro attorno, lift = altezza del volo, prop = giri delle eliche
		local st = { roll = 0, orb = 0, lift = 0, prop = 0, spin = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and body.Parent) then
				return false
			end
			st.spin = st.spin + dt * (2 + 30 * st.prop)
			local road = (S0 + UP * 0.8):Lerp(P - d * 2.2 + UP * 0.8, st.roll)
			local an = t * 6
			local around = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 2.4 * (1 - st.lift) + UP * (2 + 7 * st.lift)
			local pos = road:Lerp(around, st.orb)
			local axis = (st.orb > 0.5) and Vector3.new(-math.sin(an), 0, math.cos(an)) or d
			local cf = CFrame.lookAt(pos, pos + axis) * CFrame.Angles(0, math.pi / 2, 0)
			if st.prop < 0.1 then
				cf = cf * CFrame.Angles(st.roll * 12, 0, 0)
			end
			body.CFrame = cf
			stripe.CFrame = cf
			for i = 1, 4 do
				local sx = (i % 2 == 1) and 1 or -1
				local tw = st.spin + ((i <= 2) and 0 or math.pi / 2)
				ends[i].CFrame = cf * CFrame.new(sx * 1.35, 0, 0) * CFrame.Angles(tw, 0, 0) * CFrame.Angles(0, 0, 0.4 * sx)
			end
			return true
		end, L)
		S.say(sack, "GNAM! E QUESTA?", cO, 0.6)
		S.anim(0.6, function(a)
			st.roll = a
		end)
		S.seq({
			{ 0.6, function()
				S.say(P + UP * 6, "DOLCETTO A ROTELLE!", cP, 0.7)
				S.warn(P, 3.5, 0.8, c)
			end },
			{ 0.8, function()
				S.show("label", P + UP * 5, { tx = "ZZZRRR!", c = LIME, size = 0.9 })
				S.anim(0.3, function(a)
					st.prop = a
					st.orb = S.ease.out(a)
				end)
			end },
			{ 1.1, function()
				S.warn(P, 3.5, 1.2, c)
			end },
			{ 1.4, function()
				if u.alive then
					S.hit(u, P, 3.5, 2 * k, { knock = 6, fx = item.fx, bag = bag })
					S.show("label", P + UP * 4.5, { tx = "PIC!", c = cO, size = 0.7 })
				end
			end },
			{ 1.75, function()
				if u.alive then
					S.hit(u, P, 3.5, 2 * k, { knock = 6, fx = item.fx, bag = bag })
					S.show("label", P + UP * 4.8, { tx = "PIC!", c = cO, size = 0.7 })
				end
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "DECOLLO!", cP, 0.7)
				S.hit(u, P, 3.5, 5 * k, { knock = 0, up = 30, fx = item.fx, bag = bag })
				S.anim(0.6, function(a)
					st.lift = S.ease.out(a)
				end)
			end },
			{ 2.35, function()
				S.warn(P, 4.2, 0.75, c)
			end },
			{ 2.7, function()
				S.show("label", P + UP * 11, { tx = "SORPRESA!", c = cO, size = 1.3 })
				S.show("confetti", P + UP * 9, { c = cO, c2 = cP, n = 16 })
				st.on = false
				S.fx("pop", { c = cP, pos = body.Position, r = 2.5 })
				S.fade(body, 0.2)
				S.fade(stripe, 0.2)
				for i = 1, 4 do
					local p = ends[i]
					S.fly(p, p.Position, P + Vector3.new(math.random(-30, 30) / 10, 0.3, math.random(-30, 30) / 10), 0.4, 1, function()
						S.fade(p, 0.4)
					end, 3)
				end
			end },
			{ 3.1, function()
				if u.alive then
					S.hit(u, P, 4.2, 6 * k, { knock = 16, stun = 0.5, fx = item.fx, bag = bag })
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
				candy(ps, item)
			end, "bottino_halloween")
		end,
	}
end
