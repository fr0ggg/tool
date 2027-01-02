-- PISTA DI ATTERRAGGIO (stella T, strike): l'aereo che atterra sulla linea che tracci resta. In piu' per
-- terra, verso il nemico, si dipingono da sole le STRISCE BIANCHE della pista, e di lato compare l'omino col
-- giubbotto arancione e le palette: "DI QUA! DI QUA!". Un aeroplanino panciuto scende dolce dolce, tocca
-- terra liscio e rulla fino in fondo. "STOP!": l'omino incrocia le palette, poi le fa girare: "GIRA!".
-- L'aeroplanino fa manovra e mette la coda verso il nemico (la corsia accesa e il cerchio sono l'avviso),
-- da' gas e lo sbuffo dei motori, "FFFFUUUSH!", lo spazza via lungo la pista. L'omino: "PISTA PULITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAINT = Color3.new(1, 1, 1)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local NAVY = Color3.fromRGB(40, 60, 110)
	local AIR = Color3.fromRGB(220, 235, 255)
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
		-- la pista finisce 8 passi prima del nemico: l'aereo non lo tocca mai
		local A = P - d * 22
		local R = P - d * 8
		local dashes = {}
		for i = 1, ND do
			dashes[i] = S.part({ size = Vector3.new(0.7, 0.1, 2.4), color = PAINT, transp = 1, life = L, cf = S.face(S.ground(A + d * (i * 3)) + UP * 0.06, d) })
		end
		for i = 1, ND do
			G.after(i * 0.07, function()
				if dashes[i].Parent then
					dashes[i].Transparency = 0
				end
			end, "pista striscia")
		end
		-- l'omino con le palette, di lato alla pista (fuori dallo sbuffo)
		local M = S.ground(R + side * 5)
		local mf = S.face(M + UP * 2, -side)
		local body = S.part({ size = Vector3.new(1.4, 2, 0.8), color = ORANGE, mat = "Fabric", life = L, cf = mf })
		local legs = S.part({ size = Vector3.new(1.2, 1, 0.7), color = NAVY, mat = "Fabric", life = L, cf = S.face(M + UP * 0.5, -side) })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = Color3.fromRGB(230, 180, 140), life = L, cf = CFrame.new(M + UP * 3.6) })
		local pad = {}
		for i = 1, 2 do
			pad[i] = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = ORANGE, neon = true, life = L })
		end
		local lane = S.part({ size = Vector3.new(4, 0.08, 12), color = c, neon = true, transp = 1, life = L, cf = S.face(S.ground(R + d * 6) + UP * 0.08, d) })
		local plane = S.prop("aircraft", "plane", { item.colors[1] or PAINT, item.colors[2] or Color3.fromRGB(60, 110, 220) }, 3.4)
		-- sig = segnale dell'omino ("wave", "stop", "spin"), pos/yaw/pitch = posa dell'aereo
		local st = { sig = "wave", pos = A - d * 16 + UP * 10, yaw = 0, pitch = 0.12 }
		S.place(plane, S.face(st.pos, d))
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			for i = 1, 2 do
				local sgn = (i == 1) and 1 or -1
				local rot
				if st.sig == "stop" then
					rot = CFrame.Angles(0, 0, sgn * 2.4)
				elseif st.sig == "spin" then
					rot = CFrame.Angles(t * 12 * sgn, 0, sgn * 1.6)
				else
					rot = CFrame.Angles(0, 0, sgn * (1.2 + math.sin(t * 8) * 0.9))
				end
				pad[i].CFrame = mf * CFrame.new(sgn * 0.85, 0.8, 0) * rot * CFrame.new(0, 1, 0)
			end
			if plane.Parent then
				S.place(plane, S.face(st.pos, d) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(st.pitch, 0, 0))
			end
			return S.alive(rec)
		end, L)
		S.say(head, "DI QUA! DI QUA!", ORANGE, 0.8)
		S.seq({
			{ 0.05, function()
				-- discesa dolce e tocco liscio
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(A, a) + UP * (1 - a) * (1 - a) * 2
					st.pitch = 0.12 * (1 - a)
				end, function()
					S.show("smoke", A + UP * 0.3, { c = AIR, c2 = PAINT, n = 4, r = 1.5 })
				end)
			end },
			{ 0.65, function()
				S.anim(0.5, function(a)
					st.pos = A:Lerp(R, S.ease.out(a))
				end)
			end },
			{ 1.15, function()
				st.sig = "stop"
				S.say(head, "STOP!", ORANGE, 0.4)
			end },
			{ 1.35, function()
				st.sig = "spin"
				S.say(head, "GIRA!", ORANGE, 0.5)
				S.anim(0.4, function(a)
					st.yaw = math.pi * S.ease.inOut(a)
				end)
				S.warn(P, 3.5, 0.9, c)
				S.anim(0.3, function(a)
					if lane.Parent then
						lane.Transparency = 1 - 0.55 * a
					end
				end)
			end },
			{ 1.75, function()
				S.warn(P, 4, 0.8, c)
			end },
			{ 1.9, function()
				st.sig = "wave"
				S.show("smoke", R + d * 3 + UP, { c = AIR, c2 = PAINT, n = 5, r = 2 })
				if S.alive(rec) and u.alive then
					S.show("label", P + UP * 5, { tx = "FFF...", c = AIR, size = 0.8 })
					S.line(u, R + d * 2, P + d * 2, 3.5, 3 * k, { knock = 4, slow = 0.8, fx = item.fx, bag = rec })
				end
			end },
			{ 2.55, function()
				S.show("smoke", P + UP, { c = AIR, c2 = PAINT, n = 14, r = 4 })
				S.show("ring", R + d * 2 + UP * 1.5, { c = AIR, r = 5, n = 3 })
				S.show("props", P + UP, { c = PAINT, c2 = AIR, n = 8, mode = "ball", size = 0.4 })
				S.shake(P, 0.4)
				if S.alive(rec) and u.alive then
					S.show("label", P + UP * 6, { tx = "FFFFUUUSH!", c = AIR, size = 1.4 })
					S.line(u, R + d * 2, P + d * 4, 4, 9 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
				end
			end },
			{ 2.85, function()
				st.sig = "stop"
				S.say(head, "PISTA PULITA!", ORANGE, 0.6)
			end },
			{ 3.0, function()
				S.fade(plane, 0.35)
				for _, p in ipairs({ body, legs, head, pad[1], pad[2], lane }) do
					S.fade(p, 0.35)
				end
				for i = 1, ND do
					S.fade(dashes[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.7
			rec.expires = G.now() + 3.7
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
