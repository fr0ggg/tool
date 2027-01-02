-- SCARABEO ERCOLE (stella N, mount): cavalchi lo scarabeo grosso come un'auto che scaraventa via tutti come
-- sempre. Ogni tanto pero' fa come gli scarabei veri quando litigano per un ramo: sotto il nemico spunta un
-- lungo RAMO con le foglie, "QUESTO RAMO E' MIO!", il corno dorato si illumina (cerchio = avviso) e lo
-- scarabeo ci sale sopra. Spinge il nemico col corno, "SPINGI! SPINGI!!", poi glielo infila sotto e lo
-- ribalta di sotto con un colpo secco: "GIU' DAL RAMO!", tra una pioggia di foglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function branch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 3.3)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = S.height(model)
		local L = 3.3
		local horn = S.part({ size = Vector3.new(0.9, 0.9, h * 0.9), color = GOLD, mat = "Metal", life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = GOLD, neon = true, life = L })
		-- tilt = corno in su, bob = piegamenti
		local st = { tilt = 0.2, bob = 0 }
		S.loop(function()
			if not (horn.Parent and model.Parent and me.alive) then
				return false
			end
			local base = S.face(me.pos + UP * (h * 0.15 - st.bob), d) * CFrame.new(0, 0, -h * 0.45) * CFrame.Angles(st.tilt, 0, 0)
			horn.CFrame = base * CFrame.new(0, 0, -h * 0.45)
			tip.CFrame = base * CFrame.new(0, 0, -h * 0.9)
			return S.alive(rec)
		end, L)
		-- il ramo: un tronco lungo sotto il nemico, con due ciuffi di foglie
		local mid = (A + P) / 2 + d * 2
		local len = (P - A).Magnitude + 8
		local log = S.part({ shape = "Cylinder", size = Vector3.new(len, 1.2, 1.2), color = Color3.fromRGB(120, 85, 50), mat = "Wood", life = L,
			cf = CFrame.lookAt(S.ground(mid) + UP * 0.5, S.ground(mid) + UP * 0.5 + d) * CFrame.Angles(0, math.pi / 2, 0) })
		for j = -1, 1, 2 do
			S.part({ shape = "Ball", size = Vector3.new(2.2, 1.4, 2.2), color = Color3.fromRGB(80, 160, 60), mat = "Grass", life = L,
				cf = CFrame.new(S.ground(mid + d * (len * 0.45 * j)) + UP * 1.1) })
		end
		S.say(model, "QUESTO RAMO E' MIO!", GOLD, 0.8)
		S.show("sparkle", tip, { c = GOLD, n = 8 })
		S.warn(P, 3.8, 0.9, c)
		-- sale sul ramo fino a mettere il corno davanti al nemico
		local stop = P - d * (h * 1.2)
		if (stop - A):Dot(d) < 0 then
			stop = A
		end
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = A:Lerp(Vector3.new(stop.X, A.Y, stop.Z), S.ease.inOut(a))
			end
		end)
		local function shove(t0, txt, dmg)
			S.seq({ { t0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.25, function(a)
					st.bob = -math.sin(a * math.pi) * h * 0.25
				end)
				S.show("label", P + UP * 6, { tx = txt, c = WHITE, size = 1 })
				S.hit(me, P, 3.8, dmg, { knock = 3, fx = item.fx, bag = rec })
			end } })
		end
		shove(0.9, "SPINGI!", 4 * k)
		shove(1.4, "SPINGI!!", 4 * k)
		S.seq({
			{ 1.45, function()
				if me.alive and S.alive(rec) then
					S.warn(P, 4.2, 0.6, c)
				end
			end },
			{ 2.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- infila il corno sotto e lo ribalta giu' dal ramo
				S.anim(0.2, function(a)
					st.tilt = 0.2 + 1.1 * S.ease.back(a)
				end)
				S.show("label", P + UP * 9, { tx = "GIU' DAL RAMO!", c = GOLD, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "wedge", c = Color3.fromRGB(80, 160, 60), n = 10, size = 0.4 })
				S.hit(me, P, 4.2, 9 * k, { knock = 26, up = 26, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				S.fade(log, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 3.3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return branch(me, t, rec)
				end,
			}
		end,
	}
end
