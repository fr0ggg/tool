-- PISTA DI ATTERRAGGIO (stella T, strike): l'aereo che atterra sulla linea che tracci resta. In piu' per
-- terra fino al nemico si dipingono da sole le STRISCE BIANCHE della pista, una dopo l'altra, e in fondo
-- compare l'omino col giubbotto arancione e le palette che fa segno: "DI QUA! DI QUA!". Dal cielo scende un
-- aeroplanino panciuto che tocca terra troppo forte e RIMBALZA: "BUMP!", "BUMP!", "BUUUMP!" (ogni rimbalzo
-- ha il suo cerchio), sempre piu' vicino al nemico. All'ultimo rimbalzo si pianta sul muso proprio su di
-- lui, e l'omino applaude con le palette: "ATTERRATO... PIU' O MENO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAINT = Color3.new(1, 1, 1)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local NAVY = Color3.fromRGB(40, 60, 110)
	local ND = 5

	local function go(rec, u, dir)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		-- le strisce bianche si dipingono una dopo l'altra fino al nemico
		local A = P - d * 18
		local dashes = {}
		for i = 1, ND do
			dashes[i] = S.part({ size = Vector3.new(0.7, 0.1, 2.6), color = PAINT, transp = 1, life = L, cf = S.face(S.ground(A + d * (i * 4)) + UP * 0.06, d) })
		end
		for i = 1, ND do
			G.after(i * 0.07, function()
				if dashes[i].Parent then
					dashes[i].Transparency = 0
				end
			end, "pista striscia")
		end
		-- l'omino con le palette, oltre il nemico, che guarda verso la pista
		local M = S.ground(P + d * 6 + side * 1.5)
		local body = S.part({ size = Vector3.new(1.4, 2, 0.8), color = ORANGE, mat = "Fabric", life = L, cf = S.face(M + UP * 2, -d) })
		local legs = S.part({ size = Vector3.new(1.2, 1, 0.7), color = NAVY, mat = "Fabric", life = L, cf = S.face(M + UP * 0.5, -d) })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = Color3.fromRGB(230, 180, 140), life = L, cf = CFrame.new(M + UP * 3.6) })
		local pad = {}
		for i = 1, 2 do
			pad[i] = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = ORANGE, neon = true, life = L })
		end
		local plane = S.prop("aircraft", "plane", { item.colors[1] or PAINT, item.colors[2] or Color3.fromRGB(60, 110, 220) }, 3.4)
		S.place(plane, CFrame.new(A + UP * 40))
		-- wave = palette che fanno segno, clap = applauso, pp = posa dell'aereo { pos, pitch }
		local st = { wave = 1, clap = false, pos = A - d * 12 + UP * 14, pitch = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = S.face(M + UP * 2, -d)
			for i = 1, 2 do
				local sgn = (i == 1) and 1 or -1
				local ang
				if st.clap then
					ang = sgn * (0.3 + math.abs(math.sin(t * 14)) * 0.4)
				else
					ang = sgn * (1.2 + math.sin(t * 8) * 0.9 * st.wave)
				end
				pad[i].CFrame = cf * CFrame.new(sgn * 0.85, 0.8, 0) * CFrame.Angles(0, 0, ang) * CFrame.new(0, 1, 0)
			end
			if plane.Parent then
				S.place(plane, S.face(st.pos, d) * CFrame.Angles(st.pitch, 0, 0))
			end
			return S.alive(rec)
		end, L)
		S.say(head, "DI QUA! DI QUA!", ORANGE, 0.8)
		local B = { P - d * 10, P - d * 5, P }
		local function hop(from, to, h, t, done)
			S.anim(t, function(a)
				st.pos = from:Lerp(to, a) + UP * (h * 4 * a * (1 - a))
				st.pitch = 0.25 - a * 0.5
			end, done)
		end
		local function bump(i, r, dmg, txt, opts)
			S.fx("thud", { pos = B[i], r = r })
			S.show("label", B[i] + UP * 5, { tx = txt, c = PAINT, size = 0.8 + i * 0.2 })
			if S.alive(rec) and u.alive then
				opts.bag = rec
				opts.fx = item.fx
				S.hit(u, B[i], r, dmg * k, opts)
			end
		end
		S.warn(B[1], 3.5, 0.75, c)
		S.seq({
			{ 0.05, function()
				local from = st.pos
				S.anim(0.7, function(a)
					st.pos = from:Lerp(B[1], S.ease.inOut(a))
					st.pitch = -0.15 * (1 - a)
				end)
			end },
			{ 0.3, function()
				S.warn(B[2], 3.5, 0.75, c)
			end },
			{ 0.6, function()
				S.warn(B[3], 4.5, 0.85, c)
			end },
			{ 0.75, function()
				bump(1, 3.5, 3, "BUMP!", { knock = 4, up = 6 })
				hop(B[1], B[2], 3.5, 0.3)
			end },
			{ 1.05, function()
				bump(2, 3.5, 4, "BUMP!", { knock = 4, up = 8 })
				hop(B[2], B[3], 2.5, 0.4)
			end },
			{ 1.45, function()
				st.pitch = -0.55
				bump(3, 4.5, 9, "BUUUMP!", { knock = 16, up = 16, stun = 0.6 })
				S.show("smoke", P + UP, { c = Color3.fromRGB(220, 220, 220), c2 = Color3.fromRGB(160, 160, 160), n = 10, r = 3 })
				S.shake(P, 0.5)
			end },
			{ 1.75, function()
				S.anim(0.3, function(a)
					st.pitch = -0.55 * (1 - S.ease.bounce(a))
				end)
				st.clap = true
				S.say(head, "ATTERRATO... PIU' O MENO!", ORANGE, 0.9)
			end },
			{ 2.7, function()
				S.fade(plane, 0.4)
				for _, p in ipairs({ body, legs, head, pad[1], pad[2] }) do
					S.fade(p, 0.4)
				end
				for i = 1, ND do
					S.fade(dashes[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, u, dir)
				end
			end, "pista_atterraggio")
		end,
	}
end
