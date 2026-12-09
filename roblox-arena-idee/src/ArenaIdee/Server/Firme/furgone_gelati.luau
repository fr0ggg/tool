-- FURGONE DEI GELATI (stella H, costruzione): il furgoncino arriva di lato suonando la sua musichetta e
-- parcheggia accanto a te. Lo sportello si apre: "GELATO GRATIS!" e il gelataio ti cura. La musichetta
-- incanta il nemico (cerchio rosa): per un attimo resta li' imbambolato a guardare il furgone. Poi dallo
-- sportello vola una pallina ("FRAGOLA!") e subito dopo un cono a tre gusti che gli si spiaccica in testa:
-- "CHE FREDDO IN TESTA!", e il nemico resta congelato. Infine il furgone riparte suonando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 150, 190)
	local CREAM = Color3.fromRGB(255, 245, 225)
	local MINT = Color3.fromRGB(150, 230, 200)
	local WAFFLE = Color3.fromRGB(215, 160, 85)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life, rec.expires = 5, G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or PINK)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local d = S.dir(u, rec.ps and rec.ps.aim)
			local side = Vector3.new(-d.Z, 0, d.X)
			local park = S.ground(G.pos(u) + side * 7 + d * 3)
			local van = S.model(item, { height = 5 * sz })
			S.remove(van, 4.6)
			local face = S.face(park, -side)
			S.anim(0.6, function(a)
				if van.Parent then
					S.place(van, face * CFrame.new(0, 0, 22 * (1 - S.ease.out(a))))
				end
			end)
			S.show("glyphs", van, { tx = "~", c = c, c2 = MINT, n = 12, mode = "orbit", r = 4, dur = 2.5 })
			local hatch
			local function hatchPos()
				return S.cf(van).Position + UP * 3.2 * sz + d * 1.8 * sz
			end
			local function scoop(to, t, cols, size)
				local list = {}
				for i = 1, #cols do
					list[i] = S.part({ shape = "Ball", size = Vector3.new(size, size, size), color = cols[i], life = t + 0.2 })
				end
				local from = hatchPos()
				S.anim(t, function(a)
					local p = from:Lerp(to, a) + UP * (8 * 4 * a * (1 - a))
					for i = 1, #list do
						if list[i].Parent then
							list[i].CFrame = CFrame.new(p + UP * (i - 1) * size * 0.8)
						end
					end
				end)
			end
			local P
			S.seq({
				{ 0.7, function()
					if not (S.alive(rec) and van.Parent) then
						return
					end
					hatch = S.lid(van, { size = Vector3.new(0.2, 1.6 * sz, 3 * sz), pos = Vector3.new(1.4 * sz, 3.4 * sz, 0),
						hinge = Vector3.new(0, 0.8 * sz, 0), axis = "z", color = item.colors[2] or CREAM })
					hatch:open(0.3, 100)
					S.say(van, "GELATO GRATIS!", c, 0.9)
					if u.alive then
						G.heal(u, 20, u)
						S.fx("heal", { amt = 20, pos = G.pos(u) + UP * 3 })
					end
					local e = S.enemy(u, 45)
					if e then
						P = S.ground(G.pos(e))
						S.warn(P, 5, 0.6, c)
					end
				end },
				{ 1.3, function()
					if not (S.alive(rec) and P) then
						return
					end
					local list = S.targets(u.team, P, 5)
					for i = 1, #list do
						S.status(list[i].u, "charm", 0.9, 1, u)
					end
					S.show("glyphs", P, { tx = "~", c = c, n = 6, mode = "rise", r = 2 })
					S.say(P + UP * 6, "OOOH... GELATO...", c, 0.7)
					P = S.ground(G.pos((list[1] and list[1].u) or u))
					if list[1] then
						S.warn(P, 3, 0.6, c)
						scoop(P + UP, 0.55, { PINK }, 1.4)
					end
				end },
				{ 1.9, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 4, { tx = "FRAGOLA!", c = PINK, size = 0.8 })
					print("DBG1", k, P, S.enemy(u,45) and G.pos(S.enemy(u,45))); print("DBG1n", S.hit(u, P, 3, 4 * k, { knock = 5, slow = 1.2, fx = item.fx, bag = rec }))
					local e = S.enemy(u, 45)
					P = S.ground(e and G.pos(e) or P)
					S.warn(P, 3.5, 0.7, MINT)
					scoop(P + UP * 1.5, 0.65, { WAFFLE, PINK, CREAM, MINT }, 1.3 * sz)
				end },
				{ 2.6, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 5, { tx = "CHE FREDDO IN TESTA!", c = MINT, size = 1.1 })
					S.show("confetti", P + UP * 2, { c = PINK, c2 = MINT, n = 18 })
					print("DBG2", P, S.enemy(u,45) and G.pos(S.enemy(u,45))); print("DBG2n", S.hit(u, P, 3.5, 10 * k, { knock = 12, freeze = 1, fx = item.fx, bag = rec }), rec.sceneDmg)
				end },
				{ 3.4, function()
					if not van.Parent then
						return
					end
					if hatch then
						hatch:close(0.2)
					end
					local cf = S.cf(van)
					S.anim(0.8, function(a)
						if van.Parent then
							S.place(van, cf * CFrame.new(0, 0, 25 * a * a))
						end
					end, function()
						S.remove(van)
					end)
				end },
			})
		end,
	}
end
