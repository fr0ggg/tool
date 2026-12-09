-- BUBUSETTETE (stella K, move): il balzo a sorpresa normale resta. In piu' attorno al nemico spuntano tre
-- paia di MANI giganti chiuse come per giocare: "BUBU...". Si aprono una alla volta: la prima e' vuota
-- ("...NO!"), la seconda pure ("...NEANCHE!"), mentre davanti alla terza si accende il cerchio. Si apre
-- l'ultima e salta fuori una faccina gialla sorridente: "SETTETE!", la testata a sorpresa lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 60)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local FAKE = { "...NO!", "...NEANCHE!" }

	local function peek(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local skin = item.colors[1] or Color3.fromRGB(240, 195, 160)
		local c = G.fxColor(item.fx, item.colors[2] or YELLOW)
		local P = S.ground(G.pos(e))
		local pairs3 = {}
		local a0 = math.random() * math.pi * 2
		for i = 1, 3 do
			local a = a0 + (i - 1) * math.pi * 2 / 3
			local spot = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6 * sz
			local h = { spot = spot, open = 0, y = -4, F = S.face(spot, G.flatDir(spot, P)) }
			h.palm = {}
			h.thumb = {}
			for j = 1, 2 do
				h.palm[j] = S.part({ size = Vector3.new(1.5, 2.6, 0.45) * sz, color = skin, life = 3 })
				h.thumb[j] = S.part({ size = Vector3.new(0.4, 1, 0.4) * sz, color = skin, life = 3 })
			end
			pairs3[i] = h
			S.anim(0.3, function(t)
				h.y = -4 + 7 * S.ease.back(t)
			end)
		end
		local face = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * sz, color = c, transp = 1, life = 3 })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4) * sz, color = BLACK, transp = 1, life = 3 })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4) * sz, color = BLACK, transp = 1, life = 3 })
		local st = { facePos = nil }
		S.loop(function(dt, t)
			if st.done or not face.Parent then
				return false
			end
			for i = 1, 3 do
				local h = pairs3[i]
				local B = h.F * CFrame.new(0, h.y * sz, 0)
				for j = 1, 2 do
					local s = (j == 1) and -1 or 1
					local ang = s * h.open * math.rad(100)
					local hinge = B * CFrame.new(s * 1.5 * sz, 0, -0.6 * sz) * CFrame.Angles(0, -ang, 0)
					h.palm[j].CFrame = hinge * CFrame.new(-s * 0.75 * sz, 0, 0)
					h.thumb[j].CFrame = hinge * CFrame.new(-s * 1.45 * sz, -0.9 * sz, -0.1 * sz) * CFrame.Angles(0, 0, s * 0.6)
				end
			end
			local real = pairs3[3]
			local F = st.facePos and CFrame.new(st.facePos) or (real.F * CFrame.new(0, real.y * sz, 0.2 * sz))
			F = CFrame.lookAt(F.Position, Vector3.new(P.X, F.Position.Y, P.Z) + Vector3.new(0, 0, 0.001))
			face.CFrame = F
			eyeL.CFrame = F * CFrame.new(-0.4 * sz, 0.3 * sz, -1 * sz)
			eyeR.CFrame = F * CFrame.new(0.4 * sz, 0.3 * sz, -1 * sz)
			return t < 3
		end, 3)
		for i = 1, 3 do
			S.say(pairs3[i].spot + UP * 6 * sz, "BUBU...", skin, 0.5)
		end
		local function open(i)
			local h = pairs3[i]
			S.anim(0.2, function(t)
				h.open = S.ease.back(t)
			end)
		end
		-- la faccina vera esce dalle mani piu' vicine al nemico (scelte quando si accende il cerchio)
		local M = P
		S.seq({
			{ 0.5, function()
				open(1)
				S.say(pairs3[1].spot + UP * 6 * sz, FAKE[1], skin, 0.5)
				S.show("glyphs", pairs3[1].spot + UP * 3, { tx = "?", c = skin, mode = "rise", n = 3 })
			end },
			{ 0.6, function()
				if e.alive then
					M = S.ground(G.pos(e))
				end
				local best, bd = 3, 1e9
				for i = 1, 3 do
					local dd = (pairs3[i].spot - M).Magnitude
					if dd < bd then
						best, bd = i, dd
					end
				end
				pairs3[best], pairs3[3] = pairs3[3], pairs3[best]
				S.warn(M, 4.5 * sz, 0.8, c)
			end },
			{ 0.85, function()
				open(2)
				S.say(pairs3[2].spot + UP * 6 * sz, FAKE[2], skin, 0.5)
				S.show("glyphs", pairs3[2].spot + UP * 3, { tx = "?", c = skin, mode = "rise", n = 3 })
			end },
			{ 1.3, function()
				if not (u.alive and face.Parent) then
					return
				end
				open(3)
				face.Transparency = 0
				eyeL.Transparency = 0
				eyeR.Transparency = 0
			end },
			{ 1.4, function()
				if not (u.alive and face.Parent) then
					return
				end
				S.show("label", M + UP * 6, { tx = "SETTETE!", c = c, size = 1.5 })
				S.show("confetti", M + UP * 3, { c = c, c2 = skin, n = 12 })
				local from = face.Position
				S.anim(0.18, function(t)
					st.facePos = from:Lerp(M + UP * 2.5, S.ease.out(t))
				end)
				local _, list = S.hit(u, M, 4.5 * sz, 10 * k, { knock = 30, up = 6, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "stun", 0.9, 1, u)
				end
			end },
			{ 2.3, function()
				st.done = true
				for i = 1, 3 do
					for j = 1, 2 do
						S.fade(pairs3[i].palm[j], 0.3)
						S.fade(pairs3[i].thumb[j], 0.3)
					end
				end
				S.say(face, "HIHI!", c, 0.4)
				S.fade(face, 0.3)
				S.fade(eyeL, 0.3)
				S.fade(eyeR, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			peek(ps, item)
		end,
	}
end
