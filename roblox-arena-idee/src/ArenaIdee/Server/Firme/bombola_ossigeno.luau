-- BOMBOLA D'OSSIGENO (stella L, buff): l'aria fresca ti fa recuperare vita come sempre. In piu' la bombola ti
-- salta giu' dalla schiena e va a saltelli fino al nemico, con la valvola che perde: "PSST...". Gli si mette
-- accanto, si piega verso di lui e gli sussurra un segreto: "PSST! EHI!... SAI UNA COSA?" (il cerchio e'
-- l'avviso). Poi non resiste e glielo dice tutto d'un fiato: la valvola si apre del tutto, "FSSSHHH!", e un
-- gran getto d'aria lo spazza via, mentre la bombola rincula all'indietro: "IL SEGRETO E'... ARIA FRESCA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local SKY = Color3.fromRGB(120, 200, 255)

	local function secret(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = G.fxColor(item.fx, item.colors[2] or SKY)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local ok, m = pcall(S.model, item, { height = 2.6 })
		local tank = ok and m or S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.3, 1.3), color = WHITE })
		S.remove(tank, L)
		local valve = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cA, neon = true, life = L })
		-- pos = dove sta la bombola, hop = saltello, tilt = quanto si piega verso il nemico
		local st = { pos = O + side * 2, hop = 0, tilt = 0, face = d }
		S.loop(function(dt, t)
			if not valve.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos + UP * (1.3 + st.hop), st.pos + UP * (1.3 + st.hop) + st.face) * CFrame.Angles(-st.tilt, 0, 0)
			pcall(S.place, tank, cf)
			valve.CFrame = cf * CFrame.new(0, 1.5, -0.2)
			return true
		end, L)
		S.say(valve, "PSST...", WHITE, 0.5)
		-- due saltelli fino accanto al nemico
		local B = S.ground(P - side * 3.2 - d * 0.5)
		local mid = st.pos:Lerp(B, 0.5)
		local p0 = st.pos
		S.anim(0.3, function(a)
			st.pos = p0:Lerp(mid, a)
			st.hop = 2.5 * math.sin(a * math.pi)
		end, function()
			S.show("smoke", mid + UP * 2.5, { c = WHITE, n = 2, r = 0.6 })
			S.anim(0.3, function(a)
				st.pos = mid:Lerp(B, a)
				st.hop = 2.5 * math.sin(a * math.pi)
			end)
		end)
		local toE
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				toE = G.flatDir(B, P)
				if toE.Magnitude < 0.1 then
					toE = side
				end
				st.face = toE
				S.anim(0.3, function(a)
					st.tilt = 0.45 * a
				end)
				S.say(valve, "PSST! EHI!", WHITE, 0.5)
				S.show("smoke", valve.Position, { c = WHITE, n = 1, r = 0.5 })
				S.warn(S.ground(B + toE * 4.5), 4.5, 1.0, cA)
			end },
			{ 1.2, function()
				S.show("label", B + UP * 5.5, { tx = "...SAI UNA COSA?", c = cA, size = 0.8 })
				S.show("glyphs", valve.Position, { tx = "?", c = cA, n = 2, mode = "rise" })
			end },
			{ 1.7, function()
				if not (u.alive and toE) then
					return
				end
				local from = B + UP * 2.2
				S.show("label", B + toE * 4 + UP * 6, { tx = "FSSSHHH!", c = WHITE, size = 1.4 })
				S.fx("cone", { c = cA, dir = toE, from = from, range = 11 })
				S.show("smoke", B + toE * 4 + UP * 1.5, { c = WHITE, n = 5, r = 2 })
				S.cone(u, from, toE, 10, 55, 10 * k, { knock = 30, up = 6, stun = 0.3, fx = item.fx, bag = bag })
				-- rinculo: la bombola scivola all'indietro e traballa
				local b0 = st.pos
				S.anim(0.4, function(a)
					st.pos = b0 - toE * (3 * S.ease.out(a))
					st.tilt = 0.45 - 0.9 * math.sin(a * math.pi)
				end)
			end },
			{ 2.2, function()
				S.say(valve, "IL SEGRETO E'... ARIA FRESCA!", cA, 0.7)
			end },
			{ 2.8, function()
				S.fade(tank, 0.3)
				S.fade(valve, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				secret(ps, item)
			end, "bombola segreto")
		end,
	}
end
