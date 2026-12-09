-- COLPO SEGRETO (stella T, melee): il colpo lento e devastante del maestro resta. Al primo colpo e poi ogni
-- secondo, la mossa segreta arriva... IMPACCHETTATA: una scatola dorata con la scritta "SEGRETO" vola sopra il
-- nemico (il cerchio e' l'avviso). "CLAC!": si apre e ne cade una scatola piu' piccola, "TOC!", che si apre e
-- ne salta fuori una ancora piu' piccola, "TIC!"... poi una scatolina minuscola: "...TUTTO QUI?". L'ultima si
-- apre e ne esce una scintilla d'oro che si gonfia in un lampo enorme: "COLPO SEGRETO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local WHITE = Color3.fromRGB(255, 250, 235)
	local RED = Color3.fromRGB(210, 40, 50)

	local function box(size, col, life)
		local b = {
			body = S.part({ size = Vector3.new(size, size, size), color = col, mat = "Metal", life = life }),
			band = S.part({ size = Vector3.new(size * 1.02, size * 1.02, size * 0.2), color = RED, mat = "Fabric", life = life }),
			lid = S.part({ size = Vector3.new(size * 1.1, size * 0.22, size * 1.1), color = col, mat = "Metal", life = life }),
			size = size,
			open = 0,
		}
		return b
	end
	local function place(b, p, spin)
		if not b.body.Parent then
			return
		end
		local cf = CFrame.new(p) * CFrame.Angles(0, spin or 0, 0)
		local h = b.size / 2
		b.body.CFrame = cf
		b.band.CFrame = cf
		b.lid.CFrame = cf * CFrame.new(0, h + 0.1, h) * CFrame.Angles(-b.open * 2, 0, 0) * CFrame.new(0, 0, -h)
	end
	local function gone(b)
		S.fx("poof", { c = GOLD, pos = b.body.Position, r = b.size })
		S.remove(b.body)
		S.remove(b.band)
		S.remove(b.lid)
	end

	local function secret(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local b1 = box(3, cG, 1.4)
		local b2 = box(1.8, cG, 2)
		local b3 = box(1, cG, 2.6)
		local b4 = box(0.45, cG, 3)
		S.say(G.pos(u) + UP * 5, "LA MOSSA E' QUI DENTRO...", cG, 0.8)
		S.say(b1.body, "SEGRETO", RED, 1.1)
		S.warn(P, 3, 1, c)
		local from = G.pos(u) + UP * 3
		-- 1: la scatola grande vola sopra il nemico e gira
		-- le scatole piu' piccole viaggiano nascoste dentro quella grande
		S.anim(1, function(a)
			local p = from:Lerp(P + UP * 6, S.ease.out(math.min(1, a * 2)))
			place(b1, p, a * 6)
			place(b2, p, a * 6)
			place(b3, p, a * 6)
			place(b4, p, a * 6)
		end)
		local function drop(b, top, bottom, t, spin)
			S.anim(t, function(a)
				local p = top:Lerp(bottom, a * a)
				place(b, p, spin)
				place(b3, p, spin)
				place(b4, p, spin)
			end)
		end
		S.seq({
			{ 0.9, function()
				b1.open = 1
				place(b1, P + UP * 6, 6)
				S.show("label", P + UP * 8, { tx = "CLAC!", c = cG, size = 0.9 })
			end },
			{ 1.0, function()
				gone(b1)
				drop(b2, P + UP * 5.5, P + UP * 0.9, 0.3, 0.4)
				S.warn(P, 3, 0.9, c)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TOC!", c = WHITE, size = 0.8 })
				S.hit(u, P, 3, 3 * k, { knock = 4, fx = item.fx, bag = w })
			end },
			{ 1.75, function()
				b2.open = 1
				place(b2, P + UP * 0.9, 0.4)
			end },
			{ 1.9, function()
				gone(b2)
				local a = P + UP * 0.5
				S.anim(0.35, function(x)
					local p = a + UP * (math.sin(x * math.pi) * 3)
					place(b3, p, x * 3)
					place(b4, p, x * 3)
				end)
				S.warn(P, 4.5, 1.15, c)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TIC!", c = WHITE, size = 0.7 })
				S.hit(u, P, 3, 3 * k, { knock = 4, fx = item.fx, bag = w })
				b3.open = 1
				place(b3, P + UP * 0.5, 3)
			end },
			{ 2.45, function()
				gone(b3)
				place(b4, P + UP * 0.3, 0)
				S.say(P + UP * 3, "...TUTTO QUI?", WHITE, 0.6)
			end },
			{ 3.05, function()
				if not u.alive then
					return
				end
				b4.open = 1
				place(b4, P + UP * 0.3, 0)
				local spark = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cG, neon = true, life = 0.6, cf = CFrame.new(P + UP * 1.5) })
				S.anim(0.2, function(a)
					if spark.Parent then
						spark.Size = Vector3.new(1, 1, 1) * (0.4 + a * 8)
					end
				end, function()
					S.fade(spark, 0.3)
				end)
				gone(b4)
				S.show("label", P + UP * 8, { tx = "COLPO SEGRETO!", c = cG, size = 1.5 })
				S.show("flash", P, { c = WHITE, r = 14 })
				S.fx("nova", { c = cG, pos = P + UP, r = 6, big = true })
				S.shake(P, 0.8)
				S.hit(u, P, 4.5, 10 * k, { knock = 40, up = 14, stun = 0.6, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			secret(ps, item, w)
		end,
	}
end
