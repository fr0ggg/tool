-- NOOB (stella B): quattro principianti goffi entrano salutando a vanvera ("DOVE SONO?", "COME SI
-- SALTA?"). Ognuno a turno prova la sua "mossa segreta": parte di corsa verso il nemico, inciampa (a
-- terra compare il cerchio di dove cadra') e cade ogni volta in modo diverso: di faccia, scivolando
-- all'indietro o con una capriola sbagliata. Ogni caduta fa per sbaglio un'onda d'urto, e se prende
-- qualcuno il noob esulta "HO VINTO?!" fra i coriandoli. Se un noob viene colpito, rimbalza via chi
-- gli sta vicino con un "BOING!" (solo spinta).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 225, 60)
	local BLUE = Color3.fromRGB(60, 130, 255)
	local GREEN = Color3.fromRGB(90, 200, 90)
	local HELLO = { "DOVE SONO?", "COME SI SALTA?", "CIAO MAMMA!", "SONO FORTISSIMO!" }
	local TRY = { "GUARDATE QUA!", "MOSSA SEGRETA!", "FACILE!", "ORA CI PROVO!" }
	local FAILS = {
		{ say = "OPS!", head = CFrame.Angles(math.rad(-50), 0, 0), arms = math.rad(170), legs = math.rad(-40) }, -- di faccia
		{ say = "SCIVOLOOO!", head = CFrame.Angles(math.rad(40), 0, 0), arms = math.rad(-60), legs = math.rad(70) }, -- all'indietro
		{ say = "CAPRIOLA... NO!", head = CFrame.Angles(0, 0, math.rad(60)), arms = math.rad(120), legs = math.rad(30) }, -- capriola storta
	}

	local function pose(model, f, t)
		S.pose(model, "Head", f and f.head or CFrame.new(), t)
		S.pose(model, "ArmL", f and CFrame.Angles(f.arms, 0, math.rad(-25)) or CFrame.new(), t)
		S.pose(model, "ArmR", f and CFrame.Angles(f.arms, 0, math.rad(25)) or CFrame.new(), t)
		S.pose(model, "LegL", f and CFrame.Angles(f.legs, 0, 0) or CFrame.new(), t)
		S.pose(model, "LegR", f and CFrame.Angles(-f.legs * 0.5, 0, 0) or CFrame.new(), t)
	end

	local function trip(me, t, rec, idx, n)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local f = FAILS[((idx + n) % #FAILS) + 1]
		S.hold(me, 2)
		S.say(model, TRY[((idx + n) % #TRY) + 1], YEL, 0.8)
		-- corsa scomposta verso il nemico
		local p0 = me.pos
		local d = G.flatDir(p0, G.pos(t))
		local dist = math.clamp((G.pos(t) - p0).Magnitude - 4, 2, 9)
		local stop = S.ground(p0 + d * dist)
		local fall = S.ground(stop + d * 2.5)
		local R = 6
		me.facing = d
		S.warn(fall, R, 0.7, YEL)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(60), 0, 0), 0.15)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-60), 0, 0), 0.15)
		S.anim(0.45, function(a)
			if me.alive then
				local wob = Vector3.new(-d.Z, 0, d.X) * math.sin(a * 18) * 0.6
				me.pos = S.ground(p0:Lerp(stop, a) + wob)
			end
		end, function()
			if not me.alive then
				return
			end
			S.say(model, f.say, Color3.new(1, 1, 1), 0.8)
			pose(model, f, 0.2)
			local h0 = me.hover or 0
			S.anim(0.25, function(a)
				if me.alive then
					me.hover = h0 + 1.5 * math.sin(a * math.pi)
					me.pos = S.ground(stop:Lerp(fall, a))
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = h0
				-- la caduta: onda d'urto per sbaglio
				S.fx("quake", { pos = fall, r = R })
				S.show("ring", fall, { c = YEL, r = R, n = 2 })
				local hit = S.hit(me, fall, R, 5 * k, { knock = 50, fx = item.fx, bag = rec })
				S.seq({
					{ 0.5, function()
						if not (me.alive and model.Parent) then
							return
						end
						pose(model, nil, 0.3)
						if hit > 0 then
							S.say(model, "HO VINTO?!", GREEN, 1.2)
							S.show("confetti", model, { c = YEL, c2 = BLUE, n = 12 })
						else
							S.say(model, "...NON VALE!", BLUE, 1)
						end
					end },
				})
			end)
		end)
		return true
	end

	-- chi colpisce un noob viene rimbalzato via (solo spinta, niente danni)
	local function bouncy(me)
		local last = me.hp or 0
		local ready = 0
		local old = me.onHp
		me.onHp = function(x)
			if old then
				old(x)
			end
			local hp = x.hp or 0
			local now = G.now()
			if hp < last and x.alive and now >= ready then
				ready = now + 1
				local e = G.nearestEnemy(x.team, G.pos(x), 9)
				if e then
					G.knock(e, G.flatDir(G.pos(x), G.pos(e)) * 55 + UP * 25)
					S.show("label", G.pos(x) + UP * 4, { tx = "BOING!", c = YEL })
				end
			end
			last = hp
		end
	end

	return {
		onSpawn = function(rec)
			for i, me in ipairs(rec.units) do
				if me.alive and me.model then
					G.after((i - 1) * 0.3, function()
						if me.alive and me.model then
							S.say(me.model, HELLO[((i - 1) % #HELLO) + 1], YEL, 1.2)
							S.pose(me.model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.2)
							S.show("glyphs", me.model, { tx = "?", c = BLUE, mode = "rise", n = 3 })
						end
					end, "noob ciao")
					G.after((i - 1) * 0.3 + 0.9, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "ArmR", CFrame.new(), 0.2)
						end
					end, "noob ciao")
				end
			end
		end,
		onUnit = function(u, rec)
			local idx = #rec.units
			local n = 0
			bouncy(u)
			u.special = {
				every = 4.5,
				range = 22,
				pause = 1.8,
				next = G.now() + 1.2 + idx * 0.6,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					n = n + 1
					return trip(me, t, rec, idx, n)
				end,
			}
		end,
	}
end
