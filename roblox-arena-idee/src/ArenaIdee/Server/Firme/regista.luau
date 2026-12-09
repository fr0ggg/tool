-- REGISTA (stella P, summon): le cinque comparse confuse invadono il set come sempre, ma il regista col
-- megafono vuole la scena perfetta. Sotto il nemico segna una X di nastro giallo: "AL TUO POSTO!". Poi
-- "RIPRESA 1... AZIONE!": un urlo di megafono lo spinge via (il cerchio avvisa). "STOP! DA CAPO!": il nemico
-- viene risucchiato indietro sulla X come un film riavvolto. "RIPRESA 2... AZIONE!!", ancora piu' forte,
-- e stavolta il regista applaude contento: "BUONA LA SECONDA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TAPE = Color3.fromRGB(255, 215, 40)
	local BROWN = Color3.fromRGB(120, 80, 45)
	local HORN = Color3.fromRGB(235, 235, 225)

	local function scene(me, t, rec, horn)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, TAPE)
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local dd = G.flatDir(G.pos(me), P)
		if dd.Magnitude < 0.1 then
			dd = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		local x1 = S.part({ size = Vector3.new(3.4, 0.08, 0.45), color = TAPE, cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, math.pi / 4, 0), life = L })
		local x2 = S.part({ size = Vector3.new(3.4, 0.08, 0.45), color = TAPE, cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, -math.pi / 4, 0), life = L })
		S.say(model, "AL TUO POSTO!", cB, 0.7)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
		local function shout(at, take, word, dmg, knock)
			G.after(at - 0.6, function()
				if S.alive(rec) and me.alive then
					S.warn(P, 3.6, 0.6, c)
					S.show("label", P + UP * 7, { tx = take, c = Color3.fromRGB(255, 255, 255), size = 0.8 })
				end
			end, "regista ripresa")
			G.after(at, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(model, word, cB, 0.6)
				local from = horn.Parent and horn.Position or (G.pos(me) + UP * 3)
				S.show("ring", from, { c = HORN, r = 3, n = 2, dur = 0.35 })
				S.show("glyphs", P + UP * 2, { tx = "!", c = c, n = 6, mode = "burst" })
				S.fx("cone", { c = HORN, dir = dd, from = from, range = (P - from).Magnitude + 3 })
				S.hit(me, P - dd * 1, 3.6, dmg * k, { knock = knock, fx = item.fx, bag = rec })
			end, "regista azione")
		end
		shout(0.6, "RIPRESA 1", "AZIONE!", 3, 20)
		-- STOP! DA CAPO!: si torna sulla X
		local back
		G.after(1, function()
			if not (S.alive(rec) and t.alive) then
				return
			end
			back = S.ground(G.pos(t))
			S.say(model, "STOP! DA CAPO!", cB, 0.6)
			S.warn(back, 3, 0.55, c)
			S.show("label", back + UP * 6, { tx = "<< RIAVVOLGI", c = HORN, size = 0.8 })
		end, "regista stop")
		G.after(1.55, function()
			if not (back and S.alive(rec) and me.alive) then
				return
			end
			local away = G.flatDir(P, back)
			if away.Magnitude < 0.1 or (back - P).Magnitude < 1.2 then
				away = dd
			end
			S.fx("line", { c = TAPE, from = back + UP * 1, to = P + UP * 1, w = 0.3 })
			S.hit(me, back + away * 1.5, 3, 1 * k, { knock = math.min(30, 6 + (back - P).Magnitude * 2.5), fx = item.fx, bag = rec })
		end, "regista riavvolge")
		shout(2.3, "RIPRESA 2", "AZIONE!!", 6, 28)
		G.after(2.6, function()
			if not (S.alive(rec) and model.Parent) then
				return
			end
			S.pose(model, "ArmR", CFrame.Angles(math.rad(-60), 0, math.rad(20)), 0.12)
			S.pose(model, "ArmL", CFrame.Angles(math.rad(-60), 0, math.rad(-20)), 0.12)
			S.say(model, "BUONA LA SECONDA!", cB, 0.8)
			S.show("confetti", P + UP * 3, { c = TAPE, n = 12 })
			G.after(0.5, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.2)
					S.pose(model, "ArmL", CFrame.new(), 0.2)
				end
			end, "regista braccia")
		end, "regista buona")
		G.after(2.9, function()
			S.fade(x1, 0.3)
			S.fade(x2, 0.3)
		end, "regista nastro")
		return true
	end

	return {
		onUnit = function(u, rec)
			-- il regista e' il primo; gli altri sono le comparse confuse
			if rec.units[1] ~= u or not u.model then
				return
			end
			local model = u.model
			local h = S.height(model)
			local life = math.max(2, (rec.expires or (G.now() + 12)) - G.now() + 0.5)
			local handle = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = HORN, life = life })
			local horn = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.3, 1.3), color = Color3.fromRGB(240, 70, 50), life = life })
			S.loop(function()
				if not (model.Parent and horn.Parent and u.alive) then
					S.remove(handle)
					S.remove(horn)
					return false
				end
				local cf = S.cf(model) * CFrame.new(0.9, h * 0.25, -0.9)
				handle.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				horn.CFrame = cf * CFrame.new(0, 0, -0.75) * CFrame.Angles(0, math.pi / 2, 0)
				return true
			end, life)
			S.say(model, "SILENZIO SUL SET!", BROWN, 1.2)
			u.special = {
				every = 7,
				range = 16,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return scene(me, t, rec, horn)
				end,
			}
		end,
	}
end
