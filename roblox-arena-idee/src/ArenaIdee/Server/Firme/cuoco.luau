-- CUOCO (stella C): lo chef lancia le sue polpette bollenti come sempre. La sua specialita':
-- "OCCHIO!" e una padella parte roteando verso il nemico (cerchio d'avviso): "CLANG!". Poi fa
-- volteggiare l'impasto sopra la testa, e a ogni lancio il disco torna giu' piu' grande con sopra il
-- sugo e i salamini. Al terzo lancio "SERVITO!": la pizza enorme e fumante vola altissima e cade di
-- piatto sul nemico (la sua ombra cresce a terra = avviso). Scotta! E resta li' a fumare un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(240, 200, 130)
	local SAUCE = Color3.fromRGB(210, 50, 35)
	local SALAMI = Color3.fromRGB(150, 30, 35)
	local STEEL = Color3.fromRGB(70, 70, 80)

	local function okM(me)
		return me and me.alive and me.model and me.model.Parent
	end

	-- pizza fatta di pezzi: crosta, sugo, 4 salamini (si ridisegna a ogni frame con il raggio r)
	local function newPizza(life)
		local pz = {
			crust = S.part({ size = Vector3.new(0.3, 1, 1), shape = "Cylinder", color = DOUGH, mat = "Sand", life = life }),
			sauce = S.part({ size = Vector3.new(0.3, 1, 1), shape = "Cylinder", color = SAUCE, mat = "SmoothPlastic", transp = 1, life = life }),
			dots = {},
		}
		for i = 1, 4 do
			pz.dots[i] = S.part({ size = Vector3.new(0.12, 0.5, 0.5), shape = "Cylinder", color = SALAMI, transp = 1, life = life })
		end
		return pz
	end
	local function drawPizza(pz, cf, r, topping)
		if not pz.crust.Parent then
			return
		end
		local flat = cf * CFrame.Angles(0, 0, math.pi / 2)
		pz.crust.Size = Vector3.new(0.3, r * 2, r * 2)
		pz.crust.CFrame = flat
		pz.sauce.Size = Vector3.new(0.32, r * 1.7, r * 1.7)
		pz.sauce.CFrame = flat * CFrame.new(0.03, 0, 0)
		pz.sauce.Transparency = 1 - topping
		for i = 1, 4 do
			local a = i * math.pi / 2 + 0.6
			local d = pz.dots[i]
			d.Size = Vector3.new(0.12, r * 0.45, r * 0.45)
			d.CFrame = cf * CFrame.new(math.cos(a) * r * 0.5, 0.2, math.sin(a) * r * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
			d.Transparency = topping > 0.5 and 0 or 1
		end
	end
	local function dropPizza(pz, t)
		S.fade(pz.crust, t)
		S.fade(pz.sauce, t)
		for i = 1, 4 do
			S.fade(pz.dots[i], t)
		end
	end

	local function special(me, t, rec)
		local model = me.model
		if not (okM(me) and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local hot = G.fxColor(item.fx, Color3.fromRGB(255, 140, 40))
		local h = S.height(model)
		S.hold(me, 3.8)
		me.facing = G.flatDir(me.pos, G.pos(t))

		-- 1) la padella roteante
		S.pose(model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.2)
		S.say(model, "OCCHIO!", Color3.new(1, 1, 1), 0.6)
		local p1 = S.ground(G.pos(t))
		S.warn(p1, 3, 0.6, hot)
		S.seq({
			{ 0.6, function()
				if not (okM(me) and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-30), 0, 0), 0.1)
				local pan = S.prop("pan", "pan", { STEEL, Color3.fromRGB(40, 30, 25) }, 2)
				S.remove(pan, 1)
				S.fly(pan, me.pos + UP * h * 0.8, p1 + UP, 0.35, 2, function()
					S.remove(pan)
					if S.alive(rec) then
						local n = S.hit(me, p1, 3, 4 * k, { knock = 20, bag = rec })
						S.show("label", p1 + UP * 4, { tx = n > 0 and "CLANG!" or "CLING", c = STEEL })
					end
				end, 3)
			end },
			-- 2) l'impasto che volteggia e cresce
			{ 1.1, function()
				if not (okM(me) and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmL", CFrame.Angles(math.rad(170), 0, 0), 0.2)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(170), 0, 0), 0.2)
				local pz = newPizza(4.5)
				local words = { "UNO!", "DUE!", "TRE!" }
				local said = 0
				S.anim(1.2, function(a)
					if not okM(me) then
						return
					end
					local hop = math.abs(math.sin(a * math.pi * 3))
					local n = math.min(3, math.floor(a * 3) + 1)
					if n > said then
						said = n
						S.say(model, words[n], DOUGH, 0.4)
					end
					local r = 0.6 + a * 1.6
					local cf = CFrame.new(me.pos + UP * (h + 0.5 + hop * 3)) * CFrame.Angles(0, a * 25, 0)
					drawPizza(pz, cf, r, a)
				end, function()
					-- 3) "SERVITO!": su in alto e giu' di piatto sul nemico
					if not (okM(me) and S.alive(rec) and t.alive) then
						dropPizza(pz, 0.3)
						return
					end
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
					S.say(model, "SERVITO!", hot, 0.9)
					local land = S.ground(G.pos(t))
					S.warn(land, 5, 1, hot)
					local shade = S.part({ size = Vector3.new(0.1, 1, 1), cf = CFrame.new(land + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = Color3.new(0, 0, 0), transp = 0.5, life = 1.2 })
					local from = me.pos + UP * (h + 0.5)
					S.anim(1, function(a)
						local p = from:Lerp(land + UP * 0.3, a) + UP * (22 * 4 * a * (1 - a))
						drawPizza(pz, CFrame.new(p) * CFrame.Angles(0, a * 14, 0), 2.2 + a * 2.6, 1)
						if shade.Parent then
							shade.Size = Vector3.new(0.1, 2 + a * 8, 2 + a * 8)
						end
					end, function()
						S.remove(shade)
						if not S.alive(rec) then
							dropPizza(pz, 0.3)
							return
						end
						S.fx("blast", { pos = land, r = 5, c = hot })
						S.shake(land, 1.5)
						S.show("label", land + UP * 4, { tx = "SCOTTA!", c = hot })
						S.hit(me, land, 5, 8 * k, { knock = 35, burn = 1.5, fx = item.fx, bag = rec })
						S.show("smoke", land, { c = Color3.fromRGB(240, 240, 240), n = 6, dur = 1.5 })
						S.seq({ { 1.4, function()
							dropPizza(pz, 0.5)
						end } })
					end)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			S.say(u.model, "AI FORNELLI!", Color3.new(1, 1, 1), 1)
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				fn = function(me, t)
					return special(me, t, rec)
				end,
			}
		end,
	}
end
