-- CAMMINATORE (stella T, mount): il mezzo a due zampe che fa tremare il terreno a ogni passo resta. In piu'
-- ogni tanto si ferma: sopra la cabina si accende il suo CONTAPASSI, "9.997", e manca pochissimo al
-- traguardo del giorno! Pesta sul posto, "TUM! 9.998!", "TUM! 9.999!", e a ogni pestone una crepa corre per
-- terra fino al nemico (il cerchio e' l'avviso). All'ultimo passo salta su entrambe le zampe: "10.000 PASSI!",
-- coriandoli, e la scossa piu' grossa fa volare chi c'e' sopra. "OBIETTIVO RAGGIUNTO! DOMANI 20.000."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(150, 130, 100)
	local LCD = Color3.fromRGB(90, 255, 140)
	local COUNT = { "9.998", "9.999" }

	local function steps(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cM = item.colors[2] or Color3.fromRGB(140, 145, 150)
		local c = G.fxColor(item.fx, LCD)
		S.hold(me, 2.9)
		local h = S.height(model)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local L = 2.9
		local screen = S.part({ size = Vector3.new(3.4, 1.4, 0.2), color = Color3.fromRGB(25, 30, 30), life = L, cf = CFrame.new(A + UP * (h + 2.2)) })
		local bar = S.part({ size = Vector3.new(0.1, 0.4, 0.22), color = c, neon = true, life = L, cf = CFrame.new(A + UP * (h + 1.7)) })
		S.show("label", A + UP * (h + 3), { tx = "9.997", c = c, size = 0.9 })
		S.say(model, "QUASI A QUOTA DIECIMILA!", cM, 0.7)
		S.warn(P, 4.5, 2.0, c)
		local function crack(dmg)
			local q = S.part({ size = Vector3.new(1.4, 0.4, 1.4), color = DUST, mat = "Slate", life = 0.6 })
			S.anim(0.35, function(a)
				local p = A:Lerp(P, a)
				q.CFrame = CFrame.new(p + UP * (0.2 + 0.5 * math.abs(math.sin(a * 12)))) * CFrame.Angles(0, a * 8, 0)
			end, function()
				S.fx("thud", { pos = P, r = 3 })
				S.fade(q, 0.2)
				if dmg > 0 and S.alive(rec) and me.alive then
					S.hit(me, P, 4, dmg * k, { knock = 2, slow = 0.8, fx = item.fx, bag = rec })
				end
			end)
		end
		local function stomp(leg, i)
			S.pose(model, leg, CFrame.Angles(-0.7, 0, 0), 0.15)
			G.after(0.2, function()
				if not (model.Parent and S.alive(rec)) then
					return
				end
				S.pose(model, leg, CFrame.new(), 0.08)
				S.shake(A, 0.4)
				S.fx("jump", { c = DUST, pos = A })
				S.show("label", A + UP * (h + 3), { tx = COUNT[i], c = c, size = 0.9 })
				S.show("label", A + UP * 2, { tx = "TUM!", c = cM, size = 0.8 })
				bar.Size = Vector3.new(1 + i * 1.1, 0.4, 0.22)
				crack(i == 2 and 3 or 0)
			end, "camminatore pestone")
		end
		S.seq({
			{ 0.2, function()
				stomp("LegL", 1)
			end },
			{ 0.75, function()
				stomp("LegR", 2)
			end },
			{ 1.4, function()
				S.pose(model, "LegL", CFrame.Angles(-0.5, 0, 0), 0.2)
				S.pose(model, "LegR", CFrame.Angles(-0.5, 0, 0), 0.2)
				S.pose(model, "Head", CFrame.new(0, 1.2, 0), 0.2)
				S.say(model, "ULTIMO PASSO...", c, 0.4)
			end },
			{ 1.75, function()
				if not (model.Parent and S.alive(rec) and me.alive) then
					return
				end
				S.pose(model, "LegL", CFrame.new(), 0.07)
				S.pose(model, "LegR", CFrame.new(), 0.07)
				S.pose(model, "Head", CFrame.new(), 0.07)
				bar.Size = Vector3.new(3.4, 0.4, 0.22)
				S.show("label", A + UP * (h + 3.5), { tx = "10.000 PASSI!", c = c, size = 1.3 })
				S.show("confetti", A + UP * (h + 2), { n = 30 })
				S.fx("quake", { big = true, pos = A, r = 6 })
				S.shake(A, 0.9)
				for i = 1, 3 do
					G.after(i * 0.07, function()
						S.fx("thud", { pos = A:Lerp(P, i / 4), r = 2 })
					end, "camminatore crepa")
				end
				G.after(0.27, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.fx("crater", { pos = P, r = 4 })
					S.hit(me, P, 4.5, 10 * k, { knock = 10, up = 20, stun = 0.6, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.35, function()
				if model.Parent then
					S.say(model, "OBIETTIVO RAGGIUNTO! DOMANI 20.000.", cM, 0.8)
				end
				S.fade(screen, 0.4)
				S.fade(bar, 0.4)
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
				pause = 2.9,
				next = G.now() + 0.4,
				fn = function(me, t)
					return steps(me, t, rec)
				end,
			}
		end,
	}
end
