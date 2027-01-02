-- CALAMARI FRITTI (stella T, summon): il calamaro fritto torna in vita e spruzza, come sempre. Ogni tanto pero'
-- grida "ANELLI IN PISTA!": quattro anelli dorati e croccanti partono rotolando come ruote e girano in tondo
-- attorno al nemico (il cerchio e' l'avviso). Arriva uno spicchio di limone gigante che si strizza da solo,
-- "SPRUZZ!", e lui fa la faccia aspra e si confonde. Poi gli anelli puntano tutti al centro insieme: "CRUNCH!",
-- lo sbalzano in aria tra le briciole dorate e se ne tornano rotolando dal calamaro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 175, 70)
	local LEMON = Color3.fromRGB(255, 230, 60)
	local RIND = Color3.fromRGB(250, 250, 225)
	local NR, NS, RR = 4, 6, 1.3

	local function rings(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(t))
		local M = S.ground(me.pos)
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		S.hold(me, 3.0)
		S.say(me.model, "ANELLI IN PISTA!", cG, 0.9)
		local rs = {}
		for i = 1, NR do
			local segs = {}
			for j = 1, NS do
				segs[j] = S.part({ size = Vector3.new(1.45, 0.55, 0.55), color = (j % 2 == 0) and cG or Color3.fromRGB(215, 150, 55), life = L })
			end
			rs[i] = { segs = segs, roll = 0, pos = M, prev = M }
		end
		local wedge = S.part({ shape = "Wedge", size = Vector3.new(1.2, 2.4, 3.2), color = LEMON, transp = 1, life = L })
		local rind = S.part({ size = Vector3.new(1.3, 0.3, 3.3), color = RIND, transp = 1, life = L })
		-- orb = angolo dell'orbita, r = raggio, out = 0 partenza dal calamaro .. 1 in orbita
		local st = { orb = 0, r = 4.5, out = 0, gone = false, lemon = 0, sq = 0 }
		S.loop(function(dt, tt)
			if st.gone or not rs[1].segs[1].Parent then
				return false
			end
			st.orb = st.orb + dt * 4
			for i = 1, NR do
				local ring = rs[i]
				local an = st.orb + i * math.pi * 2 / NR
				local o = Vector3.new(math.cos(an), 0, math.sin(an))
				local target = P + o * st.r
				local p = M:Lerp(target, st.out)
				local mv = p - ring.prev
				local tg = Vector3.new(mv.X, 0, mv.Z)
				if tg.Magnitude < 0.01 then
					tg = Vector3.new(-o.Z, 0, o.X)
				else
					ring.roll = ring.roll + tg.Magnitude / RR
					tg = tg.Unit
				end
				ring.prev = p
				local axle = Vector3.new(-tg.Z, 0, tg.X)
				local C = p + UP * (RR + 0.3)
				for j = 1, NS do
					local th = (j - 0.5) * math.pi * 2 / NS + ring.roll
					local rad = UP * math.cos(th) + tg * math.sin(th)
					local tan = tg * math.cos(th) - UP * math.sin(th)
					ring.segs[j].CFrame = CFrame.fromMatrix(C + rad * RR, tan, axle)
				end
			end
			if st.lemon > 0 then
				local W = P + side * 5 + UP * (3 + 2 * (1 - st.lemon))
				local sq = 1 - 0.35 * st.sq
				wedge.Size = Vector3.new(1.2 * (2 - sq), 2.4 * sq, 3.2)
				wedge.CFrame = S.face(W, -side) * CFrame.Angles(0, math.pi / 2, 0)
				rind.CFrame = S.face(W - UP * 1.2 * sq, -side) * CFrame.Angles(0, math.pi / 2, 0)
				wedge.Transparency = 1 - st.lemon
				rind.Transparency = 1 - st.lemon
			end
			return true
		end, L)
		S.anim(0.5, function(a)
			st.out = S.ease.out(a)
		end)
		S.warn(P, 3.6, 1.1, c)
		local lk = { Q = P }
		S.seq({
			{ 0.5, function()
				S.anim(0.3, function(a)
					st.lemon = a
				end)
				S.say(P + side * 5 + UP * 6, "UN PO' DI LIMONE?", LEMON, 0.7)
			end },
			{ 0.95, function()
				S.anim(0.2, function(a)
					st.sq = math.sin(a * math.pi)
				end)
				S.fx("cone", { c = LEMON, dir = -side, from = P + side * 5 + UP * 3, range = 7 })
			end },
			{ 1.1, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPRUZZ!", c = LEMON, size = 1.1 })
				local n, list = S.hit(me, P, 3.6, 5 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
				for i = 1, n do
					S.status(list[i].u, "confuse", 0.9)
				end
			end },
			{ 1.45, function()
				S.anim(0.3, function(a)
					st.lemon = 1 - a
				end)
				S.warn(P, 3.6, 0.75, c)
				S.say(me.model or P, "CROCCANTI!", cG, 0.6)
			end },
			{ 1.9, function()
				S.anim(0.3, function(a)
					st.r = 4.5 - 4 * a * a
				end)
			end },
			{ 2.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "CRUNCH!", c = cG, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "cube", c = cG, n = 12, size = 0.3 })
				S.hit(me, P, 3.6, 7 * k, { knock = 10, up = 26, fx = item.fx, bag = rec })
				S.anim(0.6, function(a)
					st.r = 0.5 + 4 * a
					st.out = 1 - a
				end)
			end },
			{ 2.85, function()
				st.gone = true
				for i = 1, NR do
					for j = 1, NS do
						S.fade(rs[i].segs[j], 0.3)
					end
				end
				S.remove(wedge)
				S.remove(rind)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 3,
				fn = function(me, t)
					return rings(me, t, rec)
				end,
			}
		end,
	}
end
