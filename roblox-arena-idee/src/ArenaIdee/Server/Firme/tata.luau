-- TATA (stella K, summon): la tata ti segue con merendine e cerotti e ti cura come sempre. Ogni tanto pero'
-- vede il disordine attorno al nemico e batte le mani: "TUTTI A POSTO!". Accanto a lei si apre la cassetta
-- dei giocattoli e i giochi sparsi dietro al nemico ci tornano dentro di corsa, uno alla volta, passandogli
-- attraverso (il cerchio e' l'avviso): la paperella "QUA!", il trenino "CIUF!" e per ultima la palla
-- grande, "BOING!", che lo fa volare. Il coperchio si chiude: "CLAC! TUTTO IN ORDINE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 130, 170)
	local WOOD = Color3.fromRGB(170, 110, 60)
	local DUCK = Color3.fromRGB(255, 220, 50)
	local TRAIN = Color3.fromRGB(220, 50, 50)
	local BALL = Color3.fromRGB(60, 140, 255)

	local function tidy(me, t, rec)
		if rec.ordine or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cA)
		rec.ordine = true
		S.hold(me, 3.2)
		local L = 3.4
		local O = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = O + d * 3
		local box = S.part({ size = Vector3.new(3, 1.8, 2.2), color = WOOD, mat = "Wood", cf = S.face(B + UP * 0.9, d), life = L })
		local lid = S.part({ size = Vector3.new(3.1, 0.25, 2.3), color = cA, life = L })
		local lidAng = { v = 0 }
		S.loop(function()
			if not lid.Parent then
				return false
			end
			lid.CFrame = S.face(B + UP * 1.8, d) * CFrame.new(0, 0, -1.15) * CFrame.Angles(lidAng.v, 0, 0) * CFrame.new(0, 0.12, 1.15)
			return true
		end, L)
		S.anim(0.25, function(a)
			lidAng.v = -1.9 * a
		end)
		S.pose(me.model, "ArmR", CFrame.Angles(-1.4, 0, 0.3), 0.15)
		S.pose(me.model, "ArmL", CFrame.Angles(-1.4, 0, -0.3), 0.15)
		S.say(me.model, "TUTTI A POSTO!", cA, 0.9)
		S.show("label", G.pos(me) + UP * 6, { tx = "CLAP CLAP!", c = cA, size = 0.7 })
		-- i giochi sparsi dietro al nemico
		local toys = {
			{ p = S.prop("toy", "duck", { DUCK }, 1.3), tx = "QUA!", dmg = 3, r = 3, c = DUCK, off = -2.5 },
			{ p = S.part({ size = Vector3.new(1.2, 1.1, 2), color = TRAIN, life = L }), tx = "CIUF!", dmg = 3, r = 3, c = TRAIN, off = 2.5 },
			{ p = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = BALL, life = L }), tx = "BOING!", dmg = 6, r = 3.6, c = BALL, off = 0 },
		}
		S.remove(toys[1].p, L)
		for i = 1, 3 do
			local q = S.ground(P + d * 5 + side * toys[i].off) + UP * 0.7
			toys[i].from = q
			S.place(toys[i].p, S.face(q, -d))
			S.show("smoke", q, { c = toys[i].c, n = 1 })
		end
		for i = 1, 3 do
			local ty = toys[i]
			local T = 0.55 + (i - 1) * 0.65
			local Q
			G.after(T, function()
				if not S.alive(rec) then
					return
				end
				Q = S.ground(t.alive and G.pos(t) or P)
				S.warn(Q, ty.r, 0.55, c)
				S.show("label", ty.from + UP * 2.5, { tx = "...", c = ty.c, size = 0.5 })
			end, "tata avviso")
			G.after(T + 0.3, function()
				if not (S.alive(rec) and ty.p.Parent and Q) then
					return
				end
				-- corre in linea dritta: passa dal nemico e finisce nella cassetta
				local from = ty.from
				local mid = Q + UP * 0.7
				S.anim(0.25, function(a)
					if ty.p.Parent then
						S.place(ty.p, S.face(from:Lerp(mid, a), -d))
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", Q + UP * 4, { tx = ty.tx, c = ty.c, size = 0.8 + i * 0.15 })
					S.hit(me, Q, ty.r, ty.dmg * k, { knock = (i == 3) and 20 or 8, up = (i == 3) and 10 or 0, fx = item.fx, bag = rec })
					S.fly(ty.p, mid, B + UP * 1.5, 0.3, 3, function()
						S.remove(ty.p)
					end)
				end)
			end, "tata gioco")
		end
		S.seq({
			{ 2.7, function()
				S.anim(0.15, function(a)
					lidAng.v = -1.9 * (1 - a)
				end)
				S.show("label", B + UP * 3, { tx = "CLAC!", c = WOOD, size = 0.9 })
				if me.model and me.model.Parent then
					S.say(me.model, "TUTTO IN ORDINE", cA, 0.7)
					S.pose(me.model, "ArmR", CFrame.new(), 0.2)
					S.pose(me.model, "ArmL", CFrame.new(), 0.2)
				end
			end },
			{ 3.0, function()
				S.fade(box, 0.3)
				S.fade(lid, 0.3)
				S.release(me)
			end },
			{ 3.2, function()
				rec.ordine = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.2,
				next = G.now() + 0.8,
				fn = function(me, t)
					return tidy(me, t, rec)
				end,
			}
		end,
	}
end
