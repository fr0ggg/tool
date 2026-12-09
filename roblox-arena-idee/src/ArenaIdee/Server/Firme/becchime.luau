-- BECCHIME (stella S, summon): lo stormo di piccioni affamati arriva come sempre. In piu' tu spargi una SCIA DI
-- SEMI dritta fino ai piedi del nemico, con un bel mucchietto in fondo. Cinque piccioni atterrano in fila indiana
-- e seguono la scia beccando, "PIC! PIC! PIC!", con la testolina che va su e giu'. Arrivati al mucchietto si
-- mettono in cerchio attorno ai suoi piedi (il cerchio e' l'avviso), il capofila tuba "PRONTI... ORA!" e
-- "FRRRRR!": decollano tutti nello stesso istante e il ventaccio delle ali sbalza il nemico in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(140, 145, 160)
	local LIGHT = Color3.fromRGB(215, 215, 225)
	local SEED = Color3.fromRGB(215, 175, 95)
	local N = 5

	local function go(rec, u)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GREY
		local cL = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, SEED)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = U + d * 3
		local len = math.max(4, (P - A).Magnitude)
		local L = 3.6
		local seeds = {}
		for i = 1, 8 do
			local s = len * (i - 1) / 8
			seeds[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = SEED, pos = A + d * s + UP * 0.2, transp = 1, life = L })
			G.after(0.05 * i, function()
				if seeds[i].Parent then
					seeds[i].Transparency = 0
				end
			end, "becchime seme")
		end
		local mound = S.part({ shape = "Ball", size = Vector3.new(2, 0.8, 2), color = SEED, pos = P + UP * 0.2, life = L })
		local birds = {}
		for i = 1, N do
			birds[i] = S.prop("bird", "pigeon", { cG, cL }, 1.4)
			S.remove(birds[i], L)
		end
		-- s = distanza del capofila lungo la scia, ring = 0 in fila / 1 in cerchio, up = decollo
		local st = { s = -2, ring = 0, peck = 0 }
		S.loop(function(dt, t)
			if not birds[1].Parent or st.up then
				return false
			end
			for i = 1, N do
				local sp = math.min(len, math.max(0, st.s - (i - 1) * 1.6))
				local line = A + d * sp
				local ang = (i / N) * math.pi * 2
				local ringPos = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.4
				local pos = line:Lerp(ringPos, st.ring)
				local look = d
				if st.ring > 0.5 then
					look = G.flatDir(pos, P)
				end
				local bob = math.max(0, math.sin(t * 14 + i * 1.3)) * (0.5 + st.peck * 0.4)
				S.place(birds[i], S.face(pos + UP * 0.7, look) * CFrame.Angles(-bob, 0, 0))
			end
			for i = 1, #seeds do
				if seeds[i].Parent and st.s >= len * (i - 1) / 8 then
					seeds[i].Transparency = 1
				end
			end
			return true
		end, L)
		S.seq({
			{ 0.3, function()
				S.say(birds[1], "PIC! PIC! PIC!", cL, 0.8)
				S.anim(1.2, function(a)
					st.s = -2 + (len + 2) * a
				end)
			end },
			{ 1.5, function()
				S.anim(0.25, function(a)
					st.ring = S.ease.out(a)
				end)
				st.peck = 1
				S.warn(P, 4.5, 0.9, c)
				S.show("label", P + UP * 3.5, { tx = "PIC PIC PIC", c = SEED, size = 0.8 })
			end },
			{ 1.95, function()
				S.say(birds[1], "PRONTI... ORA!", cG, 0.5)
				mound.Transparency = 1
			end },
			{ 2.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.up = true
				for i = 1, N do
					local ang = (i / N) * math.pi * 2
					local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
					local p0 = S.cf(birds[i]).Position
					S.fly(birds[i], p0, p0 + out * 9 + UP * 14, 0.7, 2)
				end
				S.show("label", P + UP * 6, { tx = "FRRRRR!", c = cL, size = 1.3 })
				S.show("confetti", P + UP * 2, { c = cG, c2 = cL, n = 16, r = 4 })
				S.fx("pulse", { c = cL, pos = P + UP, r = 5 })
				S.hit(u, P, 4.5, 9 * k, { knock = 10, up = 36, stun = 0.5, fx = item.fx, bag = rec })
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				local u = S.owner(rec)
				if S.alive(rec) and u and u.alive and u.root then
					go(rec, u)
				end
			end, "becchime")
		end,
	}
end
