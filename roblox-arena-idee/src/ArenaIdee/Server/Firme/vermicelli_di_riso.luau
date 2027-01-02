-- VERMICELLI DI RISO (stella T, trap): la rete di spaghettini trasparenti resta. In piu' accanto al nemico
-- cade una MATASSA SECCA di vermicelli, bianca e dura come un nido: "CRICK! TUTTA SECCA...". Arriva uno
-- spruzzo d'acqua fresca, "AMMOLLO!", e la matassa si ammorbidisce: gli spaghettini di vetro si srotolano
-- ondeggiando e gli si attorcigliano attorno come una gabbietta tremolante (il cerchio e' l'avviso). Lui
-- resta impigliato... finche' "PUFF!": i vermicelli si gonfiano di colpo come riso soffiato, in una nuvola
-- bianca e croccante che lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NOODLE = Color3.fromRGB(245, 245, 235)
	local WATER = Color3.fromRGB(120, 200, 255)
	local N = 7
	local R = 3.2

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.CFrame = CFrame.new(a)
			return
		end
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function go(rec, spot, u, dir)
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[1] or NOODLE
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 230, 200))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 4.5)
		local L = 3.2
		local nest = S.part({ shape = "Ball", size = Vector3.new(3, 1.4, 3), color = cN, mat = "Sand", life = L, cf = CFrame.new(B + UP * 12) })
		local str = {}
		for i = 1, N do
			local an = i * math.pi * 2 / N
			str[i] = {
				o = Vector3.new(math.cos(an), 0, math.sin(an)),
				lo = S.part({ size = Vector3.new(0.2, 0.2, 1), color = cN, mat = "Glass", transp = 1, life = L }),
				hi = S.part({ size = Vector3.new(0.2, 0.2, 1), color = cN, mat = "Glass", transp = 1, life = L }),
			}
		end
		-- un = srotolamento (0..1), tw = attorcigliamento, tr = tremolio
		local st = { un = 0, tw = 0, tr = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and nest.Parent) then
				return false
			end
			if st.un > 0 then
				for i = 1, N do
					local q = str[i]
					local foot = B:Lerp(P + q.o * R, st.un) + UP * 0.2
					local an = st.tw * 1.6
					local topO = Vector3.new(q.o.X * math.cos(an) - q.o.Z * math.sin(an), 0, q.o.X * math.sin(an) + q.o.Z * math.cos(an))
					local top = B:Lerp(P + topO * (R - 0.8) + UP * 4.2, st.un) + UP * 0.6
					local wig = Vector3.new(math.sin(t * 7 + i), 0, math.cos(t * 6 + i)) * (0.5 + st.tr * 3 * math.sin(t * 40 + i))
					local mid = (foot + top) / 2 + wig
					q.lo.Transparency = 0.35
					q.hi.Transparency = 0.35
					rod(q.lo, foot, mid, 0.2)
					rod(q.hi, mid, top, 0.2)
				end
			end
			return S.alive(rec)
		end, L)
		S.fly(nest, B + UP * 12, B + UP * 0.6, 0.35, 0, function()
			S.fx("thud", { pos = B, r = 2.5 })
			S.say(B + UP * 4, "CRICK! TUTTA SECCA...", cN, 0.6)
		end)
		S.seq({
			{ 0.6, function()
				S.show("label", B + UP * 5, { tx = "AMMOLLO!", c = WATER, size = 1 })
				S.show("props", B + UP * 2, { c = WATER, c2 = Color3.new(1, 1, 1), n = 10, mode = "ball", size = 0.35 })
				S.fx("geyser", { c = WATER, pos = B, r = 2 })
				S.warn(P, R + 0.5, 0.9, c)
				S.anim(0.5, function(a)
					st.un = S.ease.out(a)
					if nest.Parent then
						nest.Size = Vector3.new(3, 1.4, 3) * (1 - 0.6 * a)
					end
				end)
				S.anim(0.9, function(a)
					st.tw = a
				end)
			end },
			{ 1.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "IMPIGLIATO!", c = cN, size = 0.9 })
				local _, list = S.hit(u, P, R + 0.5, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1, 1, u)
				end
			end },
			{ 1.6, function()
				st.tr = 0.25
				S.warn(P, 4, 0.7, c)
				S.say(P + UP * 6, "...SI GONFIA?", cN, 0.5)
			end },
			{ 2.3, function()
				st.on = false
				for i = 1, N do
					S.remove(str[i].lo)
					S.remove(str[i].hi)
				end
				S.remove(nest)
				for i = 1, 6 do
					local an = i * math.pi / 3
					local p = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 1.8 + UP * (1 + (i % 2))
					local b = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cN, mat = "Sand", life = 1, cf = CFrame.new(p) })
					S.anim(0.25, function(a)
						if b.Parent then
							local s = 0.6 + 2.6 * S.ease.back(a)
							b.Size = Vector3.new(s, s, s)
						end
					end, function()
						S.fade(b, 0.4)
					end)
				end
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PUFF!", c = cN, size = 1.4 })
				S.show("smoke", P + UP * 2, { c = cN, c2 = Color3.fromRGB(255, 250, 220), n = 10, r = 3 })
				S.hit(u, P, 4, 8 * k, { knock = 10, up = 24, fx = item.fx, bag = rec })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.5
			rec.expires = G.now() + 3.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u, dir)
				end
			end, "vermicelli_di_riso")
		end,
	}
end
