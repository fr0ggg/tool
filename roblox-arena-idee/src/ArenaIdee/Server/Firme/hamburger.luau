-- HAMBURGER (stella B): un hamburger con gli occhi fluttua davanti a te e fa "GNAM GNAM" aprendo
-- il panino come una bocca. Poi spara i suoi strati come dischi volanti sui nemici (pomodoro che
-- rallenta, insalata, formaggio che incolla, carne che spinge forte), ognuno col suo avviso.
-- Alla fine i due panini tornano da te e li addenti: ti curi di piu' se gli strati hanno colpito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BUN = Color3.fromRGB(215, 150, 70)
	local MEAT = Color3.fromRGB(110, 60, 35)
	local CHEESE = Color3.fromRGB(255, 205, 50)
	local SALAD = Color3.fromRGB(90, 200, 70)
	local TOMATO = Color3.fromRGB(225, 50, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 20)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local D = 3.2 * sz
		local bunC = item.colors[1] or BUN
		local function disc(th, d, col, shape)
			if shape == "Block" then
				return S.part({ size = Vector3.new(th, d * 0.9, d * 0.9), color = col, life = 9 })
			end
			return S.part({ shape = "Cylinder", size = Vector3.new(th, d, d), color = col, life = 9 })
		end
		-- strati dal basso: { parte, altezza, nome, colore, danno, effetto }
		local layers = {
			{ disc(0.6 * sz, D, bunC), 0, "bun" },
			{ disc(0.5 * sz, D * 1.05, item.colors[2] or MEAT), 0.55, "carne", MEAT, 8, "knock" },
			{ disc(0.15 * sz, D * 1.05, CHEESE, "Block"), 0.85, "formaggio", CHEESE, 6, "glue" },
			{ disc(0.15 * sz, D * 1.15, item.colors[3] or SALAD), 1.0, "insalata", SALAD, 6, "confuse" },
			{ disc(0.25 * sz, D * 0.9, TOMATO), 1.18, "pomodoro", TOMATO, 6, "slow" },
		}
		local top = disc(1.0 * sz, D, bunC)
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * sz, color = WHITE, life = 9 }),
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * sz, color = WHITE, life = 9 }),
			S.part({ shape = "Ball", size = Vector3.new(0.32, 0.32, 0.32) * sz, color = BLACK, life = 9 }),
			S.part({ shape = "Ball", size = Vector3.new(0.32, 0.32, 0.32) * sz, color = BLACK, life = 9 }),
		}
		rec.bits = { top }
		for _, l in ipairs(layers) do
			rec.bits[#rec.bits + 1] = l[1]
		end
		for _, e in ipairs(eyes) do
			rec.bits[#rec.bits + 1] = e
		end
		local st = { mouth = 0, face = dir, topFree = false, scale = 0.1 }
		local center = G.pos(u) + dir * 5 + UP * 1.5

		-- l'hamburger galleggia, guarda il nemico e apre la bocca (il panino di sopra)
		S.anim(0.4, function(a)
			st.scale = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.loop(function(dt, t)
			if not (S.alive(rec) and top.Parent) then
				for _, p in ipairs(rec.bits) do
					S.remove(p)
				end
				return false
			end
			if u.alive then
				center = center:Lerp(G.pos(u) + st.face * 5 + UP * 1.5, math.min(1, dt * 3))
			end
			local e = S.enemy(u, 40)
			if e then
				st.face = G.flatDir(center, G.pos(e))
			end
			local base = S.face(center + UP * math.sin(t * 3) * 0.3, st.face)
			local sc = st.scale * sz
			for _, l in ipairs(layers) do
				if not l.free and l[1].Parent then
					l[1].CFrame = base * CFrame.new(0, l[2] * sc, 0) * FLAT
				end
			end
			if not st.topFree then
				-- cardine dietro: la bocca si apre verso il nemico
				local hinge = base * CFrame.new(0, 1.35 * sc, D * 0.5)
				local lidCf = hinge * CFrame.Angles(math.rad(st.mouth), 0, 0) * CFrame.new(0, 0.5 * sc, -D * 0.5)
				top.CFrame = lidCf * FLAT
				local eyeBase = lidCf * CFrame.new(0, 0.55 * sc, -D * 0.25)
				eyes[1].CFrame = eyeBase * CFrame.new(-0.55 * sc, 0, 0)
				eyes[2].CFrame = eyeBase * CFrame.new(0.55 * sc, 0, 0)
				eyes[3].CFrame = eyeBase * CFrame.new(-0.55 * sc, 0, -0.3 * sc)
				eyes[4].CFrame = eyeBase * CFrame.new(0.55 * sc, 0, -0.3 * sc)
			end
			return true
		end, 9)

		local function chomp(at, deg)
			S.seq({
				{ at, function()
					S.anim(0.18, function(a)
						st.mouth = deg * a
					end)
				end },
				{ at + 0.22, function()
					S.anim(0.15, function(a)
						st.mouth = deg * (1 - a)
					end)
				end },
			})
		end
		S.seq({
			{ 0.45, function()
				if top.Parent then
					S.say(top, "GNAM GNAM!", CHEESE, 1)
				end
			end },
		})
		chomp(0.5, 50)
		chomp(0.9, 50)

		-- strati che volano come dischi (ognuno col suo avviso)
		local hits = 0
		S.seq({
			{ 1.35, function()
				S.anim(0.25, function(a)
					st.mouth = 75 * a
				end)
				if top.Parent then
					S.say(top, "ASSAGGIA!", TOMATO, 0.9)
				end
			end },
		})
		local order = { 5, 4, 3, 2 }
		for n, idx in ipairs(order) do
			local l = layers[idx]
			S.seq({
				{ 1.5 + (n - 1) * 0.55, function()
					if not (S.alive(rec) and l[1].Parent and u.alive) then
						return
					end
					local list = G.targets(u.team, center, 40)
					local tgt = list[((n - 1) % math.max(1, #list)) + 1]
					local land = tgt and (G.pos(tgt.u)) or (center + st.face * 18)
					land = S.ground(land) + UP
					S.warn(land - UP, 3, 0.6, l[4])
					l.free = true
					local from = l[1].Position
					S.anim(0.6, function(a)
						if l[1].Parent then
							local p = from:Lerp(land, a) + UP * (3 * 4 * a * (1 - a))
							l[1].CFrame = CFrame.new(p) * CFrame.Angles(0, a * 25, 0) * FLAT
						end
					end, function()
						if not S.alive(rec) then
							return
						end
						local opts = { fx = item.fx, knock = 12, bag = rec }
						if l[6] == "knock" then
							opts.knock = 55
						elseif l[6] == "slow" then
							opts.slow = 2
						end
						local nHit, got = S.hit(u, land, 3, l[5] * k, opts)
						if nHit > 0 then
							hits = hits + 1
						end
						for j = 1, #got do
							local v = got[j].u
							if l[6] == "glue" then
								S.status(v, "glue", 1, 1, u)
							elseif l[6] == "confuse" then
								S.status(v, "confuse", 1.5, 1, u)
							end
						end
						S.fx("poof", { pos = land, r = 2.5, c = l[4] })
						S.show("label", land + UP * 3, { tx = string.upper(l[3]) .. "!", c = l[4] })
						S.fade(l[1], 0.5)
					end)
				end },
			})
		end

		-- l'ultimo morso: i panini volano da te e li addenti
		S.seq({
			{ 4.0, function()
				if not (S.alive(rec) and top.Parent) then
					return
				end
				st.mouth = 0
				S.say(top, "MORDIMI!", BUN, 0.8)
			end },
			{ 4.5, function()
				if not (S.alive(rec) and top.Parent and u.alive) then
					return
				end
				st.topFree = true
				layers[1].free = true
				local bunParts = { top, layers[1][1] }
				for _, p in ipairs(eyes) do
					S.fade(p, 0.2)
				end
				for i, p in ipairs(bunParts) do
					local from = p.Position
					S.anim(0.4, function(a)
						if p.Parent and u.alive then
							local to = G.pos(u) + UP * (1.6 + (i == 1 and 0.5 or 0))
							p.CFrame = CFrame.new(from:Lerp(to, a)) * FLAT
							p.Size = p.Size:Lerp(Vector3.new(0.2, 0.6, 0.6), a * 0.5)
						end
					end, function()
						S.remove(p)
					end)
				end
				S.seq({
					{ 0.4, function()
						if u.alive then
							local amt = math.min(32, 12 + hits * 5)
							G.heal(u, amt, u)
							S.say(u.model, "CRONCH! +" .. amt, BUN, 1)
							S.show("props", u, { c = BUN, c2 = SALAD, mode = "ball", n = 5 })
						end
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
		end,
	}
end
