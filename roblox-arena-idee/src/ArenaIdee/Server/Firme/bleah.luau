-- BLEAH (stella K, force): la spinta schifata normale resta. Al primo colpo e poi ogni 3, attorno al nemico
-- spuntano da terra tre faccione verdi buffe che lo circondano. Una dopo l'altra gli tirano fuori la lingua
-- ("BLEAH!", "BLEH!", "BLAH!"), poi tutte insieme fanno una pernacchia vibrante: "PRRRRT!". La folata lo
-- spinge via tutto confuso e le faccione ridacchiano ("HIHI!") prima di risprofondare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 150)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WORDS = { "BLEAH!", "BLEH!", "BLAH!" }

	local function chorus(ps, item)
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
		local green = item.colors[1] or Color3.fromRGB(150, 230, 110)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 140, 50))
		local P = S.ground(G.pos(e))
		local R = 5 * sz
		S.warn(P, R, 1.4, c)
		S.show("ring", P, { c = green, r = R })
		local faces = {}
		local a0 = math.random() * math.pi
		for i = 1, 3 do
			local a = a0 + (i - 1) * math.pi * 2 / 3
			local f = { spot = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7 * sz, h = -3, ext = 0 }
			f.head = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3) * sz, color = green, life = 2.7 })
			f.eyeL = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6) * sz, color = BLACK, life = 2.7 })
			f.eyeR = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6) * sz, color = BLACK, life = 2.7 })
			f.tongue = S.part({ size = Vector3.new(0.9, 0.25, 0.2) * sz, color = PINK, life = 2.7 })
			faces[i] = f
			S.anim(0.4, function(t)
				f.h = -3 + 4.5 * S.ease.back(t)
			end)
		end
		local st = { buzz = 0, done = false }
		S.loop(function(dt, t)
			if st.done then
				return false
			end
			for i = 1, 3 do
				local f = faces[i]
				if f.head.Parent then
					local F = S.face(f.spot + UP * (f.h * sz + math.sin(t * 5 + i) * 0.2), G.flatDir(f.spot, P))
					f.head.CFrame = F
					f.eyeL.CFrame = F * CFrame.new(-0.55 * sz, 0.45 * sz, -1.25 * sz)
					f.eyeR.CFrame = F * CFrame.new(0.55 * sz, 0.45 * sz, -1.25 * sz)
					local L = math.max(0.2, f.ext * 2.6 * sz)
					local wig = math.sin(t * (st.buzz > 0 and 45 or 9) + i) * (0.15 + st.buzz * 0.3)
					f.tongue.Size = Vector3.new(0.9 * sz, 0.25 * sz, L)
					f.tongue.CFrame = F * CFrame.new(0, -0.55 * sz, -1.2 * sz) * CFrame.Angles(-0.35, wig, 0) * CFrame.new(0, 0, -L / 2)
				end
			end
			return t < 2.7
		end, 2.8)
		local function stick(i, to, time)
			local f = faces[i]
			local from = f.ext
			S.anim(time, function(t)
				f.ext = from + (to - from) * S.ease.out(t)
			end)
		end
		for i = 1, 3 do
			G.after(0.45 + (i - 1) * 0.25, function()
				if u.alive and faces[i].head.Parent then
					stick(i, 1, 0.15)
					S.say(faces[i].head, WORDS[i], green, 0.8)
				end
			end, "bleah lingua")
		end
		S.seq({
			{ 1.4, function()
				if not u.alive then
					return
				end
				st.buzz = 1
				S.show("label", P + UP * 6, { tx = "PRRRRT!", c = PINK, size = 1.4 })
				S.show("glyphs", P + UP * 2, { tx = "PRR", c = green, mode = "burst", n = 8 })
				S.shake(P, 0.6)
				local _, list = S.hit(u, P, R, 8 * k, { knock = 45, up = 8, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 1.5, 1, u)
				end
			end },
			{ 1.9, function()
				st.buzz = 0
				for i = 1, 3 do
					stick(i, 0, 0.2)
				end
				if faces[1].head.Parent then
					S.say(faces[1].head, "HIHI!", green, 0.6)
				end
			end },
			{ 2.15, function()
				for i = 1, 3 do
					local f = faces[i]
					S.anim(0.4, function(t)
						f.h = 1.5 - 4.5 * t
					end)
				end
			end },
			{ 2.6, function()
				st.done = true
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			chorus(ps, item)
		end,
	}
end
