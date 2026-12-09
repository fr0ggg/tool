-- FAGIOLINI (stella S, shoot): le raffiche di fagiolini come freccette restano. Al primo tiro e poi ogni
-- cinque, attorno al nemico piovono cinque FAGIOLINI giganti, lunghi e sottili, che si posano a terra in fila
-- come i pioli di una scala, con lui sopra quello di mezzo. Poi la prova del fagiolino fresco: uno alla volta,
-- dai bordi verso il centro, si piegano a gobba ("CRIC...") e si spezzano di colpo, "CRAC!", scattando come
-- trampolini che lo spingono verso il mezzo (il cerchio e' l'avviso). L'ultimo, proprio sotto di lui, si
-- piega tantissimo: "CRIIIC..." e "CRAAAC!", lo spara in aria tra i pezzetti verdi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAN = Color3.fromRGB(90, 170, 70)
	local LIGHT = Color3.fromRGB(150, 210, 110)
	local NB = 5
	local GAP = 2.4
	local HALF = 3
	-- ordine degli schiocchi: dai bordi verso il centro, il terzo (sotto di lui) per ultimo
	local ORDER = { 1, 5, 2, 4 }

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.fagioliniT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BEAN
		local cL = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local halves, beans = {}, {}
		for i = 1, NB do
			-- y = caduta, mid = gobba al centro, th = angolo delle meta' (<0 gobba, >0 scatto a V), gone = sparito
			beans[i] = { C = P + d * (i - 3) * GAP, y = 9 + i * 1.5, mid = 0, th = 0, gone = 0 }
			for s = 1, 2 do
				halves[#halves + 1] = S.part({ shape = "Cylinder", size = Vector3.new(HALF, 0.7, 0.7), color = (s == 1) and cB or cL, life = L })
			end
		end
		S.loop(function(dt, t)
			if not halves[1].Parent then
				return false
			end
			for i = 1, NB do
				local b = beans[i]
				local jig = (b.mid > 0.05) and math.sin(t * 50) * 0.04 or 0
				for s = 1, 2 do
					local sg = (s == 1) and 1 or -1
					local th = b.th + jig
					local v = side * sg * math.cos(th) + UP * math.sin(th)
					local ctr = b.C + UP * (0.4 + b.y + b.mid) + v * (HALF / 2 + b.gone * 2)
					local p = halves[(i - 1) * 2 + s]
					p.CFrame = CFrame.lookAt(ctr, ctr + v) * CFrame.Angles(0, math.pi / 2, 0)
					p.Transparency = b.gone
				end
			end
			return u.alive
		end, L)
		for i = 1, NB do
			S.anim(0.3, function(a)
				beans[i].y = (9 + i * 1.5) * (1 - a * a)
			end)
		end
		local function snap(i, at, bendT, dmg, big)
			local b = beans[i]
			S.seq({
				{ at - bendT, function()
					S.say(b.C + UP * 3, big and "CRIIIC..." or "CRIC...", cL, bendT)
					S.anim(bendT, function(a)
						b.mid = (big and 1.6 or 0.7) * a
						b.th = -(big and 0.5 or 0.25) * a
					end)
				end },
				{ at, function()
					b.mid = 0
					S.anim(0.2, function(a)
						b.th = 1.1 * S.ease.out(a)
					end, function()
						S.anim(0.3, function(a)
							b.gone = a
						end)
					end)
					S.show("label", b.C + UP * 4, { tx = big and "CRAAAC!" or "CRAC!", c = cB, size = big and 1.3 or 0.7 })
					S.show("props", b.C + UP, { mode = "cyl", c = cB, n = big and 10 or 4, size = 0.4 })
					if not u.alive then
						return
					end
					if big then
						S.hit(u, P, 3.2, dmg, { knock = 6, up = 22, fx = item.fx, bag = bag })
					else
						-- il trampolino spinge verso il fagiolino di mezzo
						S.hit(u, b.C - (P - b.C) * 0.3, 2.8, dmg, { knock = 8, up = 8, fx = item.fx, bag = bag })
					end
				end },
			})
		end
		S.warn(P, 5, 1.6, c)
		for j = 1, #ORDER do
			snap(ORDER[j], 0.8 + (j - 1) * 0.25, 0.35, 2 * k, false)
		end
		S.seq({
			{ 1.6, function()
				S.warn(P, 3.2, 0.65, cB)
			end },
		})
		snap(3, 2.25, 0.65, 7 * k, true)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.fagioliniT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
