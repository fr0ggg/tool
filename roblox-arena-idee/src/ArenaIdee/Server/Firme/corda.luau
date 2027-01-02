-- CORDA (stella J, move): la lanci, si aggancia e ti tira su come uno scalatore, come sempre. Poi con
-- l'altro capo fai un cappio e lo lanci al nemico (cerchio d'avviso): preso! Parte il TIRO ALLA FUNE: a
-- meta' corda sventola il fazzoletto rosso e a ogni "OH-OP!" lui viene trascinato di un passo verso di te.
-- Al terzo strattone "VINTO!": vola a gambe all'aria e la corda si affloscia a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(205, 175, 120)
	local RED = Color3.fromRGB(220, 40, 40)

	local function tug(ps, item)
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
		local cR = item.colors[1] or ROPE
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local L = 3
		local rope = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cR, mat = "Fabric", life = L })
		local hanky = S.part({ size = Vector3.new(0.1, 1, 1), color = RED, mat = "Fabric", life = L })
		local loop = {}
		for i = 1, 6 do
			loop[i] = S.part({ size = Vector3.new(0.3, 0.3, 1.6), color = cR, mat = "Fabric", life = L })
		end
		local st = { pos = u.root.Position + UP, caught = nil, slack = 0 }
		S.loop(function(dt, t)
			if not (rope.Parent and u.alive and u.root) then
				return false
			end
			if st.caught and st.caught.alive then
				st.pos = G.pos(st.caught)
			end
			-- il cappio: sei pezzi in cerchio
			for i = 1, 6 do
				local a = i * math.pi / 3 + t * (st.caught and 0 or 8)
				loop[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6) * CFrame.Angles(0, -a, 0)
			end
			local hand = u.root.Position + UP * 0.5
			local mid = (hand + st.pos) / 2 - UP * st.slack
			local len = (st.pos - hand).Magnitude
			if len > 0.2 then
				rope.Size = Vector3.new(0.25, 0.25, len)
				rope.CFrame = CFrame.lookAt((hand + st.pos) / 2 - UP * st.slack * 0.5, st.pos)
			end
			hanky.CFrame = CFrame.new(mid) * CFrame.Angles(0, t * 2, math.sin(t * 14) * 0.4) * CFrame.new(0, -0.6, 0)
			return true
		end, L)
		S.say(u.model, "UN CAPPIO!", cR, 0.7)
		S.warn(P, 3.2, 0.7, c)
		local from = st.pos
		S.anim(0.7, function(a)
			st.pos = from:Lerp(P + UP * 2.5, a) + UP * (5 * a * (1 - a))
		end, function()
			if not u.alive then
				return
			end
			local tp = G.pos(e)
			if e.alive and Vector3.new(tp.X - P.X, 0, tp.Z - P.Z).Magnitude <= 3.6 then
				st.caught = e
				S.show("label", P + UP * 6, { tx = "PRESO!", c = c, size = 1.1 })
				S.hitOne(u, e, 3 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = bag })
			else
				st.pos = P + UP * 0.3
				S.say(P + UP * 3, "MANCATO!", cR, 0.6)
			end
		end)
		local function pull(i)
			local t = st.caught
			if not (u.alive and u.root and t and t.alive) then
				return
			end
			local last = i == 3
			local toMe = G.flatDir(G.pos(t), G.pos(u))
			S.show("label", G.pos(t) + UP * 4, { tx = last and "VINTO!" or "OH-OP!", c = last and c or cR, size = last and 1.4 or 1 })
			S.hitOne(u, t, (last and 7 or 3) * k, { knock = 0, up = last and 30 or nil, stun = last and 0.6 or 0.25, fx = item.fx, bag = bag })
			G.knock(t, toMe * (last and 25 or 45) + UP * 8)
			if last then
				st.caught = nil
				S.show("confetti", G.pos(u) + UP * 3, { c = RED, n = 10 })
			end
		end
		S.seq({
			{ 1.2, function() pull(1) end },
			{ 1.7, function() pull(2) end },
			{ 2.2, function() pull(3) end },
			{ 2.4, function()
				S.anim(0.4, function(a)
					st.slack = a * 2
				end)
			end },
			{ 2.6, function()
				S.fade(rope, 0.3)
				S.fade(hanky, 0.3)
				for i = 1, 6 do
					S.fade(loop[i], 0.3)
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
			G.after(0.6, function()
				tug(ps, item)
			end, "corda fune")
		end,
	}
end
