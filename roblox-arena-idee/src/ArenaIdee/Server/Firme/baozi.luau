-- BAOZI (stella S, summon): il raviolone al vapore che inghiotte i nemici e li tiene fermi resta. Ogni tanto
-- pero' si stiracchia: "SI ALLUNGAAA...", e la sua pasta morbida si tira come una caramella mou, un ponte
-- bianco che si inarca sopra il nemico e si appoggia dall'altra parte (il cerchio e' l'avviso). Poi
-- "SQUISH!": l'arco si affloscia e lo affonda nella pasta soffice, e subito rimbalza su come un materasso,
-- "BOING!", lanciandolo in aria. La pasta torna a casa e il baozi si rimette tondo: "AAH, CHE STIRATA".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 246, 235)
	local CREAM = Color3.fromRGB(240, 225, 190)
	local N = 7

	local function stretch(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 120))
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local B = P + d * 3.5
		local L = 3.2
		S.hold(me, 3.1)
		S.say(me.model, "SI ALLUNGAAA...", c2, 0.9)
		local balls = {}
		for i = 1, N do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = (i % 3 == 0) and c2 or c1, transp = 1, life = L })
		end
		-- reach = quanto arriva lontano, h = altezza dell'arco, sag = quanto si affloscia (negativo: rimbalza)
		local st = { reach = 0, h = 2, sag = 0 }
		S.loop(function(dt, tt)
			if not balls[1].Parent then
				return false
			end
			local E = A:Lerp(B, st.reach)
			for i = 1, N do
				local s = i / N
				local wob = math.sin(tt * 7 + i) * 0.15
				local p = A:Lerp(E, s) + UP * (math.sin(math.pi * s) * st.h * (1 - st.sag) + 1.3 + wob)
				balls[i].CFrame = CFrame.new(p)
				balls[i].Transparency = (st.reach > 0.05) and 0 or 1
			end
			return true
		end, L)
		S.anim(0.8, function(a)
			st.reach = S.ease.out(a)
			st.h = 2 + 6 * a
		end)
		S.warn(P, 3.5, 1.0, c)
		S.seq({
			{ 1.3, function()
				S.anim(0.15, function(a)
					st.sag = a
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SQUISH!", c = c2, size = 1.2 })
					S.hit(me, P, 3.5, 7 * k, { knock = 0, stun = 0.5, slow = 1, fx = item.fx, bag = rec })
					S.warn(P, 3.5, 0.6, c)
				end)
			end },
			{ 2.05, function()
				S.anim(0.2, function(a)
					st.sag = 1 - 1.5 * S.ease.out(a)
				end)
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "BOING!", c = c1, size = 1.3 })
				S.hit(me, P, 3.5, 6 * k, { knock = 10, up = 20, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				S.anim(0.35, function(a)
					st.reach = 1 - a
					st.sag = -0.5 * (1 - a)
				end)
				if me.model then
					S.say(me.model, "AAH, CHE STIRATA", c2, 0.7)
				end
			end },
			{ 2.8, function()
				for i = 1, N do
					S.fade(balls[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 3,
				fn = function(me, t)
					return stretch(me, t, rec)
				end,
			}
		end,
	}
end
