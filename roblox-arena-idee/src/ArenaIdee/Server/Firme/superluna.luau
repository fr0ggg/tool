-- SUPERLUNA (stella I, buff): diventi enorme come sempre. In piu' alle tue spalle sorge una luna gigante
-- che ti illumina: la tua OMBRA si allunga per terra fino al nemico (la striscia scura e' l'avviso).
-- "OMBRA DI GIGANTE!": dall'ombra si alza un piedone nero che pesta il nemico ("STOMP!") e lascia un
-- cratere lunare. Poi la luna ti fa l'occhiolino ("BUONANOTTE!") e tramonta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 245, 200)
	local SILVER = Color3.fromRGB(210, 220, 255)
	local SHADE = Color3.fromRGB(20, 20, 35)

	local function rise(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, SILVER)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local e = S.enemy(u, 50)
		local A = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(A, P)
		local dist = math.max(4, (Vector3.new(P.X - A.X, 0, P.Z - A.Z)).Magnitude)
		local R = 4.5 * sz
		local M = 10 * sz
		-- la luna con due crateri e due occhi
		local mc = A - d * 14 + UP * 2
		local moon = S.part({ shape = "Ball", size = Vector3.new(M, M, M), color = item.colors[1] or CREAM, neon = true, transp = 0.1, life = 3.4 })
		local bits = {
			{ S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * sz, color = Color3.fromRGB(220, 205, 150), life = 3.4 }), Vector3.new(-2.2, 1.8, 0) * sz },
			{ S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = Color3.fromRGB(220, 205, 150), life = 3.4 }), Vector3.new(2.4, -2, 0) * sz },
			{ S.part({ size = Vector3.new(0.7, 1.4, 0.3) * sz, color = SHADE, life = 3.4 }), Vector3.new(-1.3, 0.6, 0) * sz },
			{ S.part({ size = Vector3.new(0.7, 1.4, 0.3) * sz, color = SHADE, life = 3.4 }), Vector3.new(1.3, 0.6, 0) * sz },
		}
		local st = { h = 0, wink = 1 }
		local shadow = S.part({ size = Vector3.new(2.6 * sz, 0.1, 0.1), color = SHADE, transp = 0.3, life = 3.2, shadow = false })
		local foot = S.part({ size = Vector3.new(3.2, 1.4, 4.6) * sz, color = SHADE, transp = 0.1, life = 2.6 })
		local toes = {}
		for i = 1, 3 do
			toes[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * sz, color = SHADE, transp = 0.1, life = 2.6 })
		end
		local fh = { y = -3, show = false }
		local F0 = S.face(P, d)
		S.loop(function(dt, t)
			if not moon.Parent then
				return false
			end
			local cf = CFrame.lookAt(mc + UP * st.h, mc + UP * st.h + d)
			moon.CFrame = cf
			for i = 1, #bits do
				local p, off = bits[i][1], bits[i][2]
				if p.Parent then
					local f = cf * CFrame.new(off.X, off.Y, -M * 0.48)
					if i == 3 then
						p.Size = Vector3.new(0.7, 1.4 * st.wink + 0.1, 0.3) * sz
					end
					p.CFrame = f
				end
			end
			if foot.Parent then
				local fc = F0 * CFrame.new(0, fh.y, 0)
				foot.CFrame = fc
				for i = 1, 3 do
					toes[i].CFrame = fc * CFrame.new((i - 2) * 1.1 * sz, 0.1, -2.5 * sz)
				end
			end
			return t < 3.3
		end, 3.4)
		S.anim(0.6, function(a)
			st.h = 12 * sz * S.ease.out(a)
		end)
		S.say(moon, "SUPERLUNA!", c, 0.8)
		-- l'ombra si allunga fino al nemico (avviso)
		G.after(0.3, function()
			if not u.alive then
				return
			end
			S.anim(0.4, function(a)
				if shadow.Parent then
					local L = dist * a
					shadow.Size = Vector3.new(2.6 * sz, 0.1, math.max(0.1, L))
					shadow.CFrame = CFrame.lookAt(A + UP * 0.12 + d * (L / 2), A + UP * 0.12 + d * (L + 1))
				end
			end)
			S.warn(P, R, 1.3, c)
		end, "superluna ombra")
		-- il piedone si alza dall'ombra
		G.after(0.75, function()
			if not (u.alive and foot.Parent) then
				return
			end
			S.show("label", P + UP * 9, { tx = "OMBRA DI GIGANTE!", c = c, size = 1.1 })
			S.anim(0.55, function(a)
				fh.y = -3 + 13 * S.ease.out(a)
			end)
		end, "superluna piede")
		G.after(1.6, function()
			if not (u.alive and foot.Parent) then
				return
			end
			S.anim(0.12, function(a)
				fh.y = 10 - 9.3 * a * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STOMP!", c = c, size = 1.4 })
				S.fx("crater", { pos = P, r = R })
				S.shake(P, 1)
				S.hit(u, P, R, 10 * k, { knock = 20, up = 8, stun = 0.6, fx = item.fx, bag = bag })
				S.fade(foot, 0.5)
				for i = 1, 3 do
					S.fade(toes[i], 0.5)
				end
			end)
		end, "superluna pestone")
		G.after(2.2, function()
			if not moon.Parent then
				return
			end
			S.anim(0.2, function(a)
				st.wink = 1 - a * 0.9
			end)
			S.say(moon, "BUONANOTTE!", c, 0.8)
			S.show("sparkle", moon, { c = c, n = 8 })
			S.anim(0.9, function(a)
				st.h = 12 * sz * (1 - a)
			end, function()
				S.fade(moon, 0.2)
				for i = 1, #bits do
					S.fade(bits[i][1], 0.2)
				end
			end)
			S.fade(shadow, 0.6)
		end, "superluna tramonto")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rise(ps, item)
		end,
	}
end
