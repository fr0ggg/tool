-- FLAGELLO (stella H, melee): la palla chiodata che gira resta. Al primo colpo e poi ogni quarto si torna
-- all'origine del flagello, la TREBBIATURA: sotto il nemico spunta di colpo un campetto di spighe dorate
-- ("SI TREBBIA!") e in cielo compare un flagello gigante. La palla batte tre volte sul campo: "TUM! TUM!
-- TUM!", la paglia vola dappertutto e l'ultima battuta, la piu' forte, lo lascia stordito tra i chicchi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHEAT = Color3.fromRGB(235, 195, 80)
	local STRAW = Color3.fromRGB(250, 225, 140)
	local IRON = Color3.fromRGB(110, 110, 120)

	local function thresh(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 18)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or IRON)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 5
		-- il campo di spighe che cresce
		local stalks = {}
		for i = 1, 12 do
			local ang = i * 2.4
			local rr = R * math.sqrt(i / 12) * 0.9
			local at = P + Vector3.new(math.cos(ang) * rr, 0, math.sin(ang) * rr)
			stalks[i] = { at = at, p = S.part({ size = Vector3.new(0.35, 0.1, 0.35), cf = CFrame.new(at), color = WHEAT, mat = "Grass", life = 2.8 }) }
		end
		S.anim(0.4, function(a)
			for i = 1, #stalks do
				local s = stalks[i]
				if s.p.Parent then
					local h = 0.1 + 2.6 * S.ease.back(a)
					s.p.Size = Vector3.new(0.35, h, 0.35)
					s.p.CFrame = CFrame.new(s.at + UP * (h / 2))
				end
			end
		end)
		S.warn(P, R, 0.8, WHEAT)
		S.say(u.model, "SI TREBBIA!", WHEAT, 0.8)
		-- il flagello gigante: manico in cielo, catena e palla
		local pivot = P - d * 7 + UP * 15
		local handle = S.part({ size = Vector3.new(0.8, 0.8, 4), cf = CFrame.lookAt(pivot, pivot - d), color = Color3.fromRGB(120, 80, 45), mat = "Wood", life = 2.8 })
		local ball = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = c, mat = "Metal", life = 2.8 })
		local chain = S.part({ size = Vector3.new(0.3, 0.3, 1), color = IRON, mat = "Metal", life = 2.8 })
		local high = P + UP * 10
		local low = P + UP * 1.8
		local function draw(pos)
			ball.CFrame = CFrame.new(pos)
			local len = (pos - pivot).Magnitude
			chain.Size = Vector3.new(0.3, 0.3, len)
			chain.CFrame = CFrame.lookAt((pos + pivot) / 2, pos)
		end
		draw(high)
		local hitTimes = { 0.8, 1.4, 2.0 }
		S.loop(function(dt, t)
			if not (ball.Parent and handle.Parent) then
				return false
			end
			-- la palla sale piano e cade di botto su ogni battuta
			local y = 1
			for i = 1, #hitTimes do
				local dt2 = t - hitTimes[i]
				if dt2 > -0.15 and dt2 <= 0 then
					y = -dt2 / 0.15
				elseif dt2 > 0 and dt2 < 0.4 then
					y = math.min(1, dt2 / 0.4)
				end
			end
			draw(low:Lerp(high, y))
			return true
		end, 2.5)
		for i = 1, 3 do
			local last = i == 3
			if i > 1 then
				S.seq({ { hitTimes[i] - 0.55, function()
					S.warn(P, R, 0.55, WHEAT)
				end } })
			end
			S.seq({ { hitTimes[i], function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = last and "TUM!!" or "TUM!", c = WHEAT, size = last and 1.3 or 0.9 })
				S.show("confetti", P + UP * 1, { c = STRAW, c2 = WHEAT, n = 14 })
				S.fx("thud", { pos = P, r = R })
				S.hit(u, P, R, (last and 8 or 5) * k, { knock = last and 20 or 4, up = last and 12 or nil, stun = last and 0.9 or nil, fx = item.fx, bag = w })
				-- le spighe si piegano un po' di piu' a ogni battuta
				for j = 1, #stalks do
					local s = stalks[j]
					if s.p.Parent then
						s.p.CFrame = CFrame.new(s.at + UP * 0.6) * CFrame.Angles(0.4 * i, j, 0)
					end
				end
			end } })
		end
		S.seq({ { 2.3, function()
			S.fx("poof", { c = STRAW, pos = P + UP, r = R })
			for j = 1, #stalks do
				S.fade(stalks[j].p, 0.4)
			end
			S.fade(ball, 0.4)
			S.fade(chain, 0.4)
			S.fade(handle, 0.4)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			thresh(ps, item, w)
		end,
	}
end
