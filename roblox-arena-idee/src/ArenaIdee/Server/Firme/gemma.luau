-- GEMMA (stella G, shoot): i tre raggi colorati partono come sempre. Al primo colpo e poi ogni quattro i
-- tre raggi si incontrano sopra il nemico e accendono un enorme LUCCICHIO a quattro punte, come quello dei
-- gioielli nelle vetrine. Intanto per terra si disegna una croce luminosa: "BLING!", la stella scatta e
-- taglia lungo i suoi quattro bracci; chi e' proprio al centro resta abbagliato per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local RAYS = { Color3.fromRGB(255, 60, 200), Color3.fromRGB(60, 220, 255), Color3.fromRGB(255, 230, 60) }

	local function bling(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or RAYS[1])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 9
		local star = P + UP * 4.5
		-- i tre raggi convergono sul punto della stella
		for i = 1, 3 do
			S.fx("line", { c = RAYS[i], from = u.root.Position + UP + side * (i - 2) * 0.6, to = star, w = 0.25 })
		end
		-- avviso: croce sul terreno
		local arms = {
			S.part({ size = Vector3.new(1.6, 0.1, L * 2), cf = S.face(P + UP * 0.07, d), color = c, neon = true, transp = 0.45, life = 0.75 }),
			S.part({ size = Vector3.new(1.6, 0.1, L * 2), cf = S.face(P + UP * 0.08, side), color = c, neon = true, transp = 0.45, life = 0.75 }),
		}
		S.warn(P, 2.4, 0.7, c)
		-- la stella a quattro punte: due bacchette incrociate e un nucleo, girate verso chi spara
		local base = CFrame.lookAt(star, star - d)
		local vbar = S.part({ size = Vector3.new(0.3, 0.1, 0.3), color = WHITE, neon = true, life = 1.2 })
		local hbar = S.part({ size = Vector3.new(0.1, 0.3, 0.3), color = WHITE, neon = true, life = 1.2 })
		local core = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, life = 1.2 })
		S.say(u.model, "BLING...", c, 0.6)
		S.anim(0.7, function(a)
			if not vbar.Parent then
				return
			end
			local s = 0.5 + 6.5 * S.ease.out(a)
			local cf = base * CFrame.Angles(0, 0, a * 1.6)
			vbar.Size = Vector3.new(0.3, s, 0.3)
			hbar.Size = Vector3.new(s, 0.3, 0.3)
			vbar.CFrame = cf
			hbar.CFrame = cf
			core.CFrame = cf
			core.Size = Vector3.new(1, 1, 1) * (1 + a)
		end)
		S.seq({ { 0.7, function()
			for i = 1, #arms do
				S.remove(arms[i])
			end
			if not u.alive then
				return
			end
			S.show("label", star + UP * 2, { tx = "BLING!", c = WHITE, size = 1.3 })
			S.show("sparkle", star, { c = c, n = 14 })
			S.flash(P, c, 6)
			local seen = {}
			local opts = { knock = 22, fx = item.fx, bag = w }
			S.sweep(u, P - d * L + UP * 2, P + d * L + UP * 2, 1.6, 7 * k, opts, seen)
			S.sweep(u, P - side * L + UP * 2, P + side * L + UP * 2, 1.6, 7 * k, opts, seen)
			S.hit(u, P, 2.2, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
			-- le quattro punte schizzano via lungo i bracci
			local dirs = { d, -d, side, -side }
			for i = 1, 4 do
				local shard = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = RAYS[(i % 3) + 1], neon = true, life = 0.6 })
				S.fly(shard, star, P + dirs[i] * L + UP * 1.5, 0.35, 1)
			end
			S.fade(vbar, 0.3)
			S.fade(hbar, 0.3)
			S.fade(core, 0.4)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			bling(ps, item, w)
		end,
	}
end
