-- GUARNIZIONE (stella T, throw): l'anellino di gomma che rimbalza e non si ferma piu' resta. In piu' attorno
-- ai piedi del nemico cade una GUARNIZIONE gigante, nera e morbida: "BOING!". Da due lati arrivano due
-- FLANGE d'acciaio, come i pezzi di un tubo da chiudere, e la stringono in mezzo: "STRINGI... STRINGI..."
-- (il cerchio e' l'avviso). La gomma si schiaccia, si allunga, trema tutta... e come un semino stretto
-- tra le dita schizza via in alto: "PLOP!", portandosi su il nemico. Le flange sbattono a vuoto, "CLANG!",
-- e la guarnizione se ne va rimbalzando: "BOING! BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(35, 35, 40)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local BOLT = Color3.fromRGB(110, 115, 125)
	local N = 12
	local R = 3.6

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RUBBER
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		local beads, fl, studs = {}, {}, {}
		for i = 1, N do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cR, mat = "SmoothPlastic", life = L })
		end
		for i = 1, 2 do
			fl[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6, 6), color = cS, mat = "Metal", life = L })
			studs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.6, 1.6), color = BOLT, mat = "Metal", life = L })
		end
		-- C = centro dell'anello, h = quota, ra = raggio lungo d (schiacciato dalle flange), rb = raggio di lato
		local st = { C = P, h = 10, ra = R, rb = R, wob = 0, fx = 9, tilt = 0 }
		S.loop(function(dt, t)
			if not beads[1].Parent then
				return false
			end
			local wob = math.sin(t * 35) * 0.35 * st.wob
			for i = 1, N do
				local a = i * 2 * math.pi / N
				local o = d * math.cos(a) * (st.ra + wob) + side * math.sin(a) * (st.rb - wob)
				local lift = math.sin(a) * st.tilt
				beads[i].CFrame = CFrame.new(st.C + o + UP * (0.8 + st.h + lift))
			end
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				local fp = P + d * sg * st.fx + UP * 2.6
				fl[i].CFrame = CFrame.lookAt(fp, fp + side)
				studs[i].CFrame = CFrame.lookAt(fp + d * sg * 0.6, fp + d * sg * 0.6 + side)
			end
			return S.alive(rec)
		end, L)
		S.warn(P, 3.6, 0.9, c)
		S.anim(0.6, function(a)
			st.h = 10 * (1 - S.ease.bounce(a))
		end)
		S.seq({
			{ 0.6, function()
				S.say(P + UP * 5, "BOING!", cR, 0.5)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.hit(u, P, 3.6, 3 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
				S.warn(P, 4, 1.0, c)
				S.say(P + UP * 6, "STRINGI... STRINGI...", cS, 0.9)
				S.anim(0.9, function(a)
					local b = S.ease.inOut(a)
					st.fx = 9 - 6.6 * b
					st.ra = R - 1.9 * b
					st.rb = R + 1.6 * b
					st.wob = a
				end)
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.wob = 0
				S.show("label", P + UP * 7, { tx = "PLOP!", c = cR, size = 1.3 })
				S.hit(u, P, 4, 8 * k, { knock = 6, up = 40, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					st.h = 14 * S.ease.out(a)
					st.ra = R - 1.9 + 1.9 * a
					st.rb = R + 1.6 - 1.6 * a
					st.tilt = a * 2
				end)
				S.anim(0.2, function(a)
					st.fx = 2.4 - 1.2 * a
				end, function()
					S.show("label", P + UP * 4, { tx = "CLANG!", c = cS, size = 0.9 })
					S.shake(P, 0.5)
				end)
			end },
			{ 2.45, function()
				S.say(P + UP * 16, "BOING! BOING!", cR, 0.7)
				local C0 = st.C
				local far = P + side * 14 - d * 3
				S.anim(1, function(a)
					st.C = C0:Lerp(far, a)
					st.h = 14 * (1 - a) + math.abs(math.sin(a * math.pi * 3)) * 4
				end)
			end },
			{ 2.5, function()
				S.fade(fl[1], 0.4)
				S.fade(fl[2], 0.4)
				S.fade(studs[1], 0.4)
				S.fade(studs[2], 0.4)
			end },
			{ 3.4, function()
				for i = 1, N do
					S.fade(beads[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "guarnizione")
		end,
	}
end
