-- LAMINATOIO (stella T, strike): i due rulli enormi che stendono una fila di nemici restano. In piu' attorno al
-- nemico si monta un LAMINATOIO da fabbrica: due rulli d'acciaio uno sopra l'altro su due fiancate, e accanto
-- il cartello dello SPESSORE. Il laminatoio passa avanti e indietro tre volte, ogni volta piu' stretto:
-- "SPESSORE 3!", "SPESSORE 2!", "SPESSORE 1!" (ogni passata ha la sua striscia d'avviso), e il nemico si
-- assottiglia come una sfoglia, piccolo e lento. Al traguardo "1 MILLIMETRO!"... "BOING!": torna tondo di
-- colpo come una molla e schizza in aria, mentre i rulli si inceppano tra sbuffi di vapore bianco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(165, 170, 180)
	local RUST = Color3.fromRGB(170, 90, 50)
	local SIGN = Color3.fromRGB(250, 220, 60)
	local STEAM = Color3.fromRGB(245, 245, 250)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RUST
		local c = G.fxColor(item.fx, SIGN)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.3
		local top = S.part({ shape = "Cylinder", size = Vector3.new(7.6, 2.4, 2.4), color = cS, mat = "Metal", life = L })
		local low = S.part({ shape = "Cylinder", size = Vector3.new(7.6, 1.4, 1.4), color = cS, mat = "Metal", life = L })
		local plates = {}
		for i = 1, 2 do
			plates[i] = S.part({ size = Vector3.new(0.6, 8, 3), color = cR, mat = "DiamondPlate", life = L })
		end
		local sg = S.ground(P - side * 6.5)
		S.part({ size = Vector3.new(0.3, 4, 0.3), cf = CFrame.new(sg + UP * 2), color = cR, life = L })
		local board = S.part({ size = Vector3.new(3.2, 1.6, 0.3), cf = S.face(sg + UP * 4.6, -d), color = SIGN, life = L })
		-- x = posizione lungo la corsia, gap = luce tra i rulli, spin = rotazione, rise = montaggio
		local st = { x = -5, gap = 5, spin = 0, rise = 0, jam = 0 }
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local C = P + d * st.x
			local jig = st.jam * math.sin(t * 50) * 0.25
			local base = S.face(C + UP * (st.rise * 1 - 1), d)
			low.CFrame = base * CFrame.new(0, 0.7, 0) * CFrame.Angles(-st.spin, 0, 0)
			top.CFrame = base * CFrame.new(jig, 1.4 + st.gap + 1.2, 0) * CFrame.Angles(st.spin, 0, 0)
			for i = 1, 2 do
				local sx = (i == 1) and -4.1 or 4.1
				plates[i].CFrame = base * CFrame.new(sx, 4, 0)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		local passes = {
			{ t = 0.3, from = -5, to = 5, gap = 5, tx = "SPESSORE 3!" },
			{ t = 1.15, from = 5, to = -5, gap = 3.5, tx = "SPESSORE 2!" },
			{ t = 2.0, from = -5, to = 5, gap = 2, tx = "SPESSORE 1!" },
		}
		for i = 1, #passes do
			local ps = passes[i]
			S.seq({
				{ ps.t, function()
					if not S.alive(rec) then
						return
					end
					S.part({ size = Vector3.new(7.6, 0.12, 10), cf = S.face(P + UP * 0.08, d), color = c, neon = true, transp = 0.55, life = 0.6 })
					S.warn(P, 3.5, 0.55, c)
					S.say(board, ps.tx, SIGN, 0.55)
					S.anim(0.25, function(a)
						st.gap = st.gap + (ps.gap - st.gap) * a
					end)
				end },
				{ ps.t + 0.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local seen = {}
					S.anim(0.3, function(a, dt)
						local prev = P + d * st.x
						st.x = ps.from + (ps.to - ps.from) * a
						st.spin = st.spin + dt * 14
						local now = P + d * st.x
						local hit = S.sweep(u, prev + UP * 1.5, now + UP * 1.5, 3.4, 4 * k, { knock = 2, stun = 0.3, slow = 1.5, fx = item.fx, bag = rec }, seen)
						for j = 1, #hit do
							S.status(hit[j], "shrink", 2.5, 1, u)
							S.show("label", G.pos(hit[j]) + UP * 4, { tx = "SCHIAC!", c = cS, size = 0.9 })
						end
					end)
				end },
			})
		end
		S.seq({
			{ 2.9, function()
				S.say(board, "1 MILLIMETRO!", SIGN, 0.7)
				S.warn(P, 3.6, 0.65, c)
			end },
			{ 3.55, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.jam = 1
				S.show("label", P + UP * 7, { tx = "BOING!", c = cR, size = 1.4 })
				S.show("ring", P + UP * 1, { c = SIGN, r = 5 })
				S.show("smoke", P + d * st.x + UP * 4, { c = STEAM, n = 6, r = 3 })
				S.hit(u, P, 3.6, 8 * k, { knock = 8, up = 28, fx = item.fx, bag = rec })
			end },
			{ 3.95, function()
				st.jam = 0
				S.fade(top, 0.25)
				S.fade(low, 0.25)
				S.fade(board, 0.25)
				for i = 1, 2 do
					S.fade(plates[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "laminatoio")
		end,
	}
end
