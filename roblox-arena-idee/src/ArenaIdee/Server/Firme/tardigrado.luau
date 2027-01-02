-- TARDIGRADO (stella F, evocazione): l'orsetto d'acqua lento e cicciottello carica come sempre. Ogni
-- tanto si secca: si arrotola in una pallina rugosa ("CRIPTOBIOSI!") che intanto non sente i colpi,
-- rotola verso il nemico lungo la striscia d'avviso e, arrivato, si reidrata di colpo con uno spruzzo
-- d'acqua ("SPLASH!") che bagna e spinge via chi c'e' vicino. Poi torna orsetto, con un po' di vita in piu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DRY = Color3.fromRGB(190, 160, 110)
	local WATER = Color3.fromRGB(90, 180, 255)

	local function hide(model)
		local saved = {}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 1 then
				saved[#saved + 1] = { d, d.Transparency }
				d.Transparency = 1
			end
		end
		return saved
	end
	local function show(saved)
		for i = 1, #saved do
			if saved[i][1].Parent then
				saved[i][1].Transparency = saved[i][2]
			end
		end
	end

	local function tun(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cd = item.colors[1] or DRY
		local cw = G.fxColor(item.fx, WATER)
		local D = math.clamp(S.height(model) * 1.1, 2.5, 6)
		S.hold(me, 2.4)
		local saved = hide(model)
		local guard = not me.invulnerable
		if guard then
			me.invulnerable = true
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(D, D, D), color = cd, mat = "Sand", cf = CFrame.new(me.pos + UP * D / 2), life = 2.5 })
		S.say(ball, "CRIPTOBIOSI!", cd, 0.8)
		S.fx("poof", { c = cd, pos = me.pos, r = D })
		local A = me.pos
		local B = S.ground(G.pos(t))
		local dir = G.flatDir(A, B)
		local len = (B - A).Magnitude
		local strip = S.part({ size = Vector3.new(D, 0.15, len), cf = S.face((A + B) / 2 + UP * 0.1, dir), color = cd, neon = true, transp = 0.5, life = 1.3 })
		S.warn(B, 4.5, 1.3, cw)
		local function wake()
			show(saved)
			if guard then
				me.invulnerable = nil
			end
			S.remove(ball)
			S.remove(strip)
		end
		G.after(0.8, function()
			if not (me.alive and S.alive(rec) and ball.Parent) then
				wake()
				return
			end
			local seen, last = {}, A + UP * D / 2
			S.anim(0.5, function(a)
				if not (me.alive and ball.Parent) then
					return
				end
				me.pos = S.ground(A:Lerp(B, a))
				local np = me.pos + UP * D / 2
				ball.CFrame = CFrame.new(np) * CFrame.Angles(a * 12, 0, 0)
				S.sweep(me, last, np, D / 2, 4 * k, { knock = 15, fx = item.fx, bag = rec }, seen)
				last = np
			end, function()
				wake()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("geyser", { c = cw, pos = B, r = 4.5 })
				S.show("label", B + UP * 5, { tx = "SPLASH!", c = cw })
				S.hit(me, B, 4.5, 8 * k, { knock = 50, slow = 1.5, fx = item.fx, bag = rec })
				G.heal(me, 30, me)
				S.say(model, "AH, CHE BELLO!", cw, 0.8)
			end)
		end, "tardigrado")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 1.8,
				next = G.now() + 0.8,
				fn = function(me, t)
					return tun(me, t, rec)
				end,
			}
		end,
	}
end
